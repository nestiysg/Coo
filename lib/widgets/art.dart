import 'package:flutter/widgets.dart';

import '../data/models.dart';
import '../theme.dart';
import 'characters.dart';

/// Soft background behind each stage's art (follows the light / dark theme).
Map<StageId, Color> get stageTint => {
  StageId.planning: CooColors.cream,
  StageId.pregnancy: CooColors.peachSoft,
  StageId.baby: CooColors.sunSoft,
  StageId.toddler: CooColors.tealSoft,
  StageId.preschool: CooColors.brandSoft,
  StageId.school: CooColors.lilacSoft,
};

/// A small scene of the bird family for each stage, used on hero cards.
class StageScene extends StatelessWidget {
  const StageScene({super.key, required this.stage, this.size = 120});
  final StageId stage;
  final double size;

  @override
  Widget build(BuildContext context) {
    final small = size * 0.6;
    final children = switch (stage) {
      StageId.planning => [
        BoBird(size: small, wave: true),
        Egg(size: size * 0.5),
        CooBird(size: small),
      ],
      StageId.pregnancy => [
        CooBird(size: size, acc: const {Accessory.bow, Accessory.steth}),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Egg(size: size * 0.55, cracked: true),
        ),
      ],
      StageId.baby => [
        CooBird(size: size),
        PipBird(size: small, sleep: true, tuft: false),
      ],
      StageId.toddler => [BoBird(size: size, wave: true), PipBird(size: small)],
      StageId.preschool => [
        PipBird(size: size * 0.75, acc: const {Accessory.bow}, wave: true),
        CooBird(size: size),
      ],
      StageId.school => [
        BoBird(size: small, wave: true),
        PipBird(size: size * 0.8, acc: const {Accessory.bag, Accessory.cap}),
        CooBird(size: small),
      ],
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: children,
    );
  }
}

class CategoryMeta {
  const CategoryMeta(this.id, this.label, this.hint, this._tint, this.art);
  final RecordCategory id;
  final String label;
  final String hint;
  final Color Function() _tint;

  /// Follows the light / dark theme.
  Color get tint => _tint();
  final Widget Function(double size) art;
}

final List<CategoryMeta> categories = [
  CategoryMeta(
    RecordCategory.health,
    'Health & scans',
    'Check-ups, scans, test results',
    () => CooColors.peachSoft,
    (s) => CooBird(size: s, acc: const {Accessory.bow, Accessory.steth}),
  ),
  CategoryMeta(
    RecordCategory.vaccines,
    'Vaccines',
    'Every dose, with date',
    () => CooColors.tealSoft,
    (s) => BoBird(size: s),
  ),
  CategoryMeta(
    RecordCategory.growth,
    'Growth',
    'Weight, height, head size',
    () => CooColors.sunSoft,
    (s) => PipBird(size: s),
  ),
  CategoryMeta(
    RecordCategory.milestones,
    'Milestones',
    'Firsts worth remembering',
    () => CooColors.cream,
    (s) => Egg(size: s, cracked: true, peek: true),
  ),
  CategoryMeta(
    RecordCategory.documents,
    'Documents',
    'Certificates, IDs, school forms',
    () => CooColors.lilacSoft,
    (s) => PipBird(size: s, acc: const {Accessory.bag}),
  ),
];

CategoryMeta categoryMeta(RecordCategory id) =>
    categories.firstWhere((c) => c.id == id);
