import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../core/widgets/app_snack.dart';
import '../../core/widgets/photo_picker.dart';
import '../../data/models/models.dart';
import '../../data/repositories/audit_repository.dart';
import '../../routes/app_routes.dart';
import '../../services/sync_service.dart';

class SampleFormController extends GetxController {
  final _repo = Get.find<AuditRepository>();
  final _sync = Get.find<SyncService>();
  final SubjectRef subject = Get.arguments as SubjectRef;

  final productCtrl = TextEditingController();
  final reasonCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final cropStatusCtrl = TextEditingController();
  final techniqueCtrl = TextEditingController();
  final sealCtrls = {for (final k in SampleKind.values) k: TextEditingController()};

  final mapPng = Rxn<Uint8List>();
  final sealImages = <SampleKind, String>{}.obs;
  final isSaving = false.obs;

  /// Seal parts that must have a seal number.
  static const requiredSeals = [SampleKind.lab, SampleKind.cu];

  /// Live state for the section chips ("Required", "2/4 filled").
  final hasProduct = false.obs;
  final detailsFilled = 0.obs;
  final hasRequiredSeals = false.obs;

  List<TextEditingController> get detailCtrls => [reasonCtrl, locationCtrl, cropStatusCtrl, techniqueCtrl];

  @override
  void onInit() {
    super.onInit();
    if (subject.products.length == 1) productCtrl.text = subject.products.first;
    productCtrl.addListener(_refresh);
    for (final c in [...detailCtrls, ...sealCtrls.values]) {
      c.addListener(_refresh);
    }
    _refresh();
  }

  void _refresh() {
    hasProduct.value = productCtrl.text.trim().isNotEmpty;
    detailsFilled.value = detailCtrls.where((c) => c.text.trim().isNotEmpty).length;
    hasRequiredSeals.value = requiredSeals.every((k) => sealCtrls[k]!.text.trim().isNotEmpty);
  }

  @override
  void onClose() {
    productCtrl.dispose();
    for (final c in detailCtrls) {
      c.dispose();
    }
    for (final c in sealCtrls.values) {
      c.dispose();
    }
    super.onClose();
  }

  Future<void> drawMap() async {
    final result = await Get.toNamed(Routes.sketch);
    if (result is Uint8List) mapPng.value = result;
  }

  Future<void> scanSeal(SampleKind kind) async {
    final code = await Get.toNamed(Routes.scanner);
    if (code is String && code.isNotEmpty) sealCtrls[kind]!.text = code;
  }

  Future<void> pickSealImage(SampleKind kind) async {
    final path = await PhotoPicker.pick();
    if (path != null) sealImages[kind] = path;
  }

  /// "Add": needs the product name and the Lab and CU seal numbers.
  Future<void> save() async {
    final product = productCtrl.text.trim();
    final missing = [
      if (product.isEmpty) 'name of product',
      for (final k in requiredSeals)
        if (sealCtrls[k]!.text.trim().isEmpty) '${k.label.toLowerCase()} seal no',
    ];
    if (missing.isNotEmpty) {
      AppSnack.error('Almost there', 'Please add: ${missing.join(', ')}.');
      return;
    }
    final seals = <SampleKind, SealEntry>{
      for (final k in SampleKind.values)
        if (sealCtrls[k]!.text.trim().isNotEmpty)
          k: SealEntry(sealNo: sealCtrls[k]!.text.trim(), imagePath: sealImages[k]),
    };

    isSaving.value = true;
    try {
      await _repo.saveSample(
        FieldSample(
          id: 'sample${DateTime.now().microsecondsSinceEpoch}',
          subjectId: subject.id,
          product: product,
          reason: reasonCtrl.text.trim(),
          locationDescription: locationCtrl.text.trim(),
          cropStatus: cropStatusCtrl.text.trim(),
          technique: techniqueCtrl.text.trim(),
          mapPng: mapPng.value,
          seals: seals,
          createdAt: DateTime.now(),
        ),
      );
      _sync.enqueue();
      Get.back(result: true);
      AppSnack.success('Sample added', product);
    } finally {
      isSaving.value = false;
    }
  }
}
