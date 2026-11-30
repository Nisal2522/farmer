import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/widgets/action_tile.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/page_header.dart';
import '../../core/widgets/surfaces.dart';
import '../../data/models/models.dart';
import '../../routes/app_routes.dart';
import 'farmer_controller.dart';

class FarmerView extends GetView<FarmerController> {
  const FarmerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final f = controller.farmer.value;
      return Scaffold(
        extendBody: true,
        body: AmbientBackground(
          child: CustomScrollView(
            slivers: [
              PageHeader(
                title: f.name,
                subtitle: '${f.code} · Plot ${f.plot} · ${f.address}',
                bottom: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final c in f.certifications) SummaryChip(c, icon: Icons.verified_rounded),
                        SummaryChip('Field ${f.fieldStatus}'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        HeaderStat('${f.totalAreaHa}', 'hectares'),
                        HeaderStat('${f.certificationDate.year}', 'certified', end: true),
                      ],
                    ),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
                sliver: SliverList.list(
                  children: [
                    const SectionHeader('Audit workspace', padding: EdgeInsets.fromLTRB(4, 4, 4, 12)),
                    _Workspace(f).entrance(0),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _Workspace extends GetView<FarmerController> {
  const _Workspace(this.f);

  final Farmer f;

  @override
  Widget build(BuildContext context) {
    return ActionGrid(
      childAspectRatio: 1.6,
      children: [
        CenteredActionTile(
          icon: Icons.edit_square,
          title: 'Changes',
          subtitle: 'Farmer Changes',
          onTap: () => controller.open(Routes.farmerChanges, arguments: f),
        ),
        CenteredActionTile(
          icon: Icons.account_box_outlined,
          title: 'Details',
          subtitle: 'Farmer Details',
          onTap: () => controller.open(Routes.farmerDetails, arguments: f),
        ),
        CenteredActionTile(
          icon: Icons.photo_camera_outlined,
          title: 'Field Photos',
          subtitle: 'Farmer Field Photos',
          onTap: () => controller.open(Routes.photos),
        ),
        CenteredActionTile(
          icon: Icons.note_add_outlined,
          title: 'Audit Notes',
          subtitle: 'Farmer Audit Notes',
          onTap: () => controller.open(Routes.notes),
        ),
        CenteredActionTile(
          icon: Icons.pin_drop_outlined,
          title: 'Point Location',
          subtitle: 'Farmer Property GPS',
          onTap: () => controller.open(Routes.location),
        ),
        CenteredActionTile(
          icon: Icons.description_outlined,
          title: 'Sample Info',
          subtitle: 'Farmer Sample Info',
          // Opens the "Add New Sample" form straight away.
          onTap: () => controller.open(Routes.sampleForm),
        ),
      ],
    );
  }
}
