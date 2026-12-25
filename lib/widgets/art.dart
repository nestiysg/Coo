import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme.dart';
import 'nestiy.dart';

/// Coo's soft colour for each stage, behind Nestiy (follows the light / dark theme).
Map<StageId, Color> get stageTint => {
  StageId.planning: CooColors.pinkSoft,
  StageId.pregnancy: CooColors.peachSoft,
  StageId.baby: CooColors.sunSoft,
  StageId.toddler: CooColors.tealSoft,
  StageId.preschool: CooColors.cream,
  StageId.school: CooColors.lilacSoft,
};

/// The stage's strong colour, for its icon in the stage strip.
Color stageColor(StageId stage) => switch (stage) {
  StageId.planning => const Color(0xFFE8608A),
  StageId.pregnancy => const Color(0xFFFF6A5E),
  StageId.baby => const Color(0xFFE0A100),
  StageId.toddler => const Color(0xFF2A9E8F),
  StageId.preschool => const Color(0xFFE07B39),
  StageId.school => const Color(0xFF6C6FE0),
};

/// Nestiy's pose for each stage of the journey, each with the stage's prop.
NestiyPose stagePose(StageId stage) => switch (stage) {
  StageId.planning => NestiyPose.cooHeart,
  StageId.pregnancy => NestiyPose.cooEgg,
  StageId.baby => NestiyPose.cooBottle,
  StageId.toddler => NestiyPose.cooBlocks,
  StageId.preschool => NestiyPose.cooCrayon,
  StageId.school => NestiyPose.cooSchoolbag,
};

/// The stage's picture on hero cards: Nestiy in the stage's pose.
class StageScene extends StatelessWidget {
  const StageScene({super.key, required this.stage, this.size = 120});
  final StageId stage;
  final double size;

  @override
  Widget build(BuildContext context) =>
      NestiyImage(stagePose(stage), size: size);
}

/// A small line icon for each stage, used in the stage strip at the top of the Journey.
IconData stageIcon(StageId stage) => switch (stage) {
  StageId.planning => Icons.favorite_border_rounded,
  StageId.pregnancy => Icons.egg_outlined,
  StageId.baby => Icons.child_friendly_outlined,
  StageId.toddler => Icons.toys_outlined,
  StageId.preschool => Icons.palette_outlined,
  StageId.school => Icons.backpack_outlined,
};

class StageIcon extends StatelessWidget {
  const StageIcon({super.key, required this.stage, this.size = 26, this.color});
  final StageId stage;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      Icon(stageIcon(stage), size: size, color: color ?? CooColors.muted);
}

class CategoryMeta {
  const CategoryMeta(this.id, this.label, this.hint, this.pose, this._tint);
  final RecordCategory id;
  final String label;
  final String hint;
  final NestiyPose pose;
  final Color Function() _tint;

  /// The soft colour behind the picture (follows the light / dark theme).
  Color get tint => _tint();
  Widget art(double size) => NestiyImage(pose, size: size);
}

final List<CategoryMeta> categories = [
  CategoryMeta(
    RecordCategory.health,
    'Health & scans',
    'Check-ups, scans, test results',
    NestiyPose.cooCheckup,
    () => CooColors.peachSoft,
  ),
  CategoryMeta(
    RecordCategory.vaccines,
    'Vaccines',
    'Every dose, with date',
    NestiyPose.cooSticker,
    () => CooColors.tealSoft,
  ),
  CategoryMeta(
    RecordCategory.growth,
    'Growth',
    'Weight, height, head size',
    NestiyPose.cooRuler,
    () => CooColors.sunSoft,
  ),
  CategoryMeta(
    RecordCategory.milestones,
    'Milestones',
    'Firsts worth remembering',
    NestiyPose.celebrate,
    () => CooColors.pinkSoft,
  ),
  CategoryMeta(
    RecordCategory.documents,
    'Documents',
    'Certificates, IDs, school forms',
    NestiyPose.cooFolder,
    () => CooColors.lilacSoft,
  ),
];

CategoryMeta categoryMeta(RecordCategory id) =>
    categories.firstWhere((c) => c.id == id);
