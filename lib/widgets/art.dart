import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme.dart';
import 'nestiy.dart';

/// Background behind each stage's picture: the neutral inner panel of the puffy tiles
/// (follows the light / dark theme).
Map<StageId, Color> get stageTint => {
  for (final s in StageId.values) s: CooColors.soft,
};

/// Nestiy's pose for each stage of the journey. (Poses with a prop for each stage, such as an
/// egg, a bottle or a school bag, are still to be drawn and approved in Admin > Mascot.)
NestiyPose stagePose(StageId stage) => switch (stage) {
  StageId.planning => NestiyPose.thinking,
  StageId.pregnancy => NestiyPose.idea,
  StageId.baby => NestiyPose.sleeping,
  StageId.toddler => NestiyPose.party,
  StageId.preschool => NestiyPose.generic,
  StageId.school => NestiyPose.travel,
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
  const CategoryMeta(this.id, this.label, this.hint, this.pose);
  final RecordCategory id;
  final String label;
  final String hint;
  final NestiyPose pose;

  /// The neutral inner panel behind the picture (follows the light / dark theme).
  Color get tint => CooColors.soft;
  Widget art(double size) => NestiyImage(pose, size: size);
}

const List<CategoryMeta> categories = [
  CategoryMeta(
    RecordCategory.health,
    'Health & scans',
    'Check-ups, scans, test results',
    NestiyPose.listening,
  ),
  CategoryMeta(
    RecordCategory.vaccines,
    'Vaccines',
    'Every dose, with date',
    NestiyPose.wink,
  ),
  CategoryMeta(
    RecordCategory.growth,
    'Growth',
    'Weight, height, head size',
    NestiyPose.flying,
  ),
  CategoryMeta(
    RecordCategory.milestones,
    'Milestones',
    'Firsts worth remembering',
    NestiyPose.celebrate,
  ),
  CategoryMeta(
    RecordCategory.documents,
    'Documents',
    'Certificates, IDs, school forms',
    NestiyPose.working,
  ),
];

CategoryMeta categoryMeta(RecordCategory id) =>
    categories.firstWhere((c) => c.id == id);
