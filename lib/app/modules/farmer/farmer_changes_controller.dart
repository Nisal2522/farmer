import 'package:get/get.dart';

import '../../data/models/models.dart';

class FarmerChangesController extends GetxController {
  final Farmer farmer = Get.arguments as Farmer;

  static const basicSection = 'Basic details';

  /// Farm-level fields (total area, USDA harvest).
  List<FieldChange> get basic => farmer.changes.where((c) => c.section == basicSection).toList();

  /// Per-crop fields, grouped by crop name in the order they arrive.
  Map<String, List<FieldChange>> get crops {
    final map = <String, List<FieldChange>>{};
    for (final c in farmer.changes) {
      if (c.section == basicSection) continue;
      map.putIfAbsent(c.section, () => []).add(c);
    }
    return map;
  }
}
