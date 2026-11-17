/// The Coo bird family, drawn as SVG so they stay crisp at any size.
/// - Coo: the mama bird and the app's guide (coral, pink bow)
/// - Bo:  the papa bird (teal, glasses)
/// - Pip: the child, who grows from an egg into a schoolchild
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/models.dart';

const _coral = '#FF7A6B', _coralD = '#E85B4D';
const _teal = '#45C2B1', _tealD = '#2A9E8F';
const _sun = '#FFD255', _sunD = '#F2B632';
const _belly = '#FFF1E2',
    _beak = '#FF9F2E',
    _ink = '#2B2118',
    _cheek = '#FF8FA3';

enum Accessory { bow, glasses, cap, bag, steth, headset }

String _birdSvg({
  required String body,
  required String dark,
  Set<Accessory> acc = const {},
  bool sleep = false,
  bool tuft = true,
  bool wave = false,
}) {
  final eyes = sleep
      ? '<path d="M36 50q4 4 8 0M56 50q4 4 8 0" stroke="$_ink" stroke-width="2.6" fill="none" stroke-linecap="round"/>'
      : '<circle cx="40" cy="49" r="4.6" fill="$_ink"/><circle cx="60" cy="49" r="4.6" fill="$_ink"/>'
            '<circle cx="41.6" cy="47.4" r="1.6" fill="#fff"/><circle cx="61.6" cy="47.4" r="1.6" fill="#fff"/>';
  final wing = wave
      ? '<ellipse cx="86" cy="46" rx="8" ry="15" fill="$dark" transform="rotate(35 86 46)"/>'
      : '<ellipse cx="84" cy="64" rx="8" ry="14" fill="$dark" transform="rotate(-18 84 64)"/>';
  final a = StringBuffer();
  if (acc.contains(Accessory.bow)) {
    a.write(
      '<g transform="translate(64 22) rotate(18)"><path d="M0 0l-10-7v14zM0 0l10-7v14z" fill="$_cheek"/>'
      '<circle r="3.2" fill="#ff6f8a"/></g>',
    );
  }
  if (acc.contains(Accessory.glasses)) {
    a.write(
      '<g fill="none" stroke="$_ink" stroke-width="2"><circle cx="40" cy="49" r="8"/>'
      '<circle cx="60" cy="49" r="8"/><path d="M48 49h4"/></g>',
    );
  }
  if (acc.contains(Accessory.cap)) {
    a.write(
      '<path d="M30 26l20-10 20 10-20 9z" fill="$_ink"/><path d="M38 30v7q12 6 24 0v-7" fill="#3a3a3a"/>'
      '<path d="M70 26v12" stroke="$_sun" stroke-width="2"/><circle cx="70" cy="39" r="2.4" fill="$_sun"/>',
    );
  }
  if (acc.contains(Accessory.bag)) {
    a.write(
      '<rect x="78" y="52" width="16" height="22" rx="5" fill="#5B7CFA"/>'
      '<rect x="80" y="62" width="12" height="7" rx="2" fill="#7f9bff"/>'
      '<path d="M80 54q-6 2-9 12" stroke="#3d5bd6" stroke-width="3" fill="none"/>',
    );
  }
  if (acc.contains(Accessory.steth)) {
    a.write(
      '<path d="M36 74q14 12 28 0" stroke="#555" stroke-width="2.4" fill="none"/>'
      '<circle cx="64" cy="74" r="3.6" fill="#999"/>',
    );
  }
  if (acc.contains(Accessory.headset)) {
    a.write(
      '<path d="M22 50q0-34 28-34t28 34" stroke="$_ink" stroke-width="3" fill="none"/>'
      '<rect x="17" y="46" width="9" height="14" rx="4" fill="$_ink"/>'
      '<rect x="74" y="46" width="9" height="14" rx="4" fill="$_ink"/>',
    );
  }
  return '<svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">'
      '<ellipse cx="50" cy="95" rx="24" ry="3.5" fill="#000" fill-opacity="0.08"/>'
      '<path d="M42 86v7M58 86v7M38 93h8M54 93h8" stroke="$_beak" stroke-width="3" stroke-linecap="round"/>'
      '${tuft ? '<path d="M48 22q-4-12 4-14q-2 6 3 6q-2 6-7 8z" fill="$dark"/>' : ''}'
      '<ellipse cx="50" cy="56" rx="35" ry="33" fill="$body"/>'
      '<ellipse cx="50" cy="68" rx="21" ry="19" fill="$_belly"/>'
      '<ellipse cx="16" cy="64" rx="8" ry="14" fill="$dark" transform="rotate(18 16 64)"/>'
      '$wing$eyes'
      '<circle cx="31" cy="58" r="4.5" fill="$_cheek" fill-opacity="0.55"/>'
      '<circle cx="69" cy="58" r="4.5" fill="$_cheek" fill-opacity="0.55"/>'
      '<path d="M45 56l5 6 5-6z" fill="$_beak"/>'
      '$a</svg>';
}

String _eggSvg({bool cracked = false, bool peek = false}) =>
    '<svg viewBox="0 0 100 100" xmlns="http://www.w3.org/2000/svg">'
    '<ellipse cx="50" cy="94" rx="22" ry="3.5" fill="#000" fill-opacity="0.08"/>'
    '<path d="M50 8C28 8 18 46 18 62c0 18 14 30 32 30s32-12 32-30C82 46 72 8 50 8z" fill="#FFF4DD" stroke="#F1D9A8" stroke-width="2"/>'
    '<circle cx="38" cy="40" r="4" fill="#F7D98C"/><circle cx="62" cy="58" r="5" fill="#F7D98C"/>'
    '<circle cx="44" cy="74" r="3" fill="#F7D98C"/>'
    '${cracked ? '<path d="M22 50l10 6 8-8 10 8 9-9 9 8 10-5" stroke="#d9b56f" stroke-width="2.4" fill="none" stroke-linejoin="round"/>' : ''}'
    '${peek ? '<g transform="translate(0 -6)"><circle cx="43" cy="44" r="3.2" fill="$_ink"/><circle cx="57" cy="44" r="3.2" fill="$_ink"/><path d="M46 49l4 4 4-4z" fill="$_beak"/></g>' : ''}'
    '<path d="M30 26q6-10 14-12" stroke="#fff" stroke-width="4" stroke-linecap="round" fill="none" stroke-opacity="0.8"/>'
    '</svg>';

const _nestSvg =
    '<svg viewBox="0 0 220 70" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M10 18q100 70 200 0q-6 46-100 50Q16 64 10 18z" fill="#B07A4F"/>'
    '<path d="M10 18q100 46 200 0" stroke="#8A5A36" stroke-width="5" fill="none" stroke-linecap="round"/>'
    '<g stroke="#8A5A36" stroke-width="2.4" stroke-linecap="round" stroke-opacity="0.7">'
    '<path d="M30 34l30 10M70 44l40 4M120 48l40-6M160 40l28-12M50 52l40 6M110 58l40-4"/></g>'
    '<g stroke="#D9A574" stroke-width="2" stroke-linecap="round"><path d="M40 40l24 6M130 50l30-6M90 60l26 0"/></g>'
    '</svg>';

const _logoSvg =
    '<svg viewBox="0 0 32 32" xmlns="http://www.w3.org/2000/svg">'
    '<path d="M4 16q12 12 24 0q-2 10-12 11Q6 26 4 16z" fill="#FF5A4E"/>'
    '<circle cx="16" cy="11" r="6" fill="#FF5A4E"/><circle cx="18" cy="10" r="1.4" fill="#fff"/></svg>';

class _Svg extends StatelessWidget {
  const _Svg(this.svg, this.width, [this.height]);
  final String svg;
  final double width;
  final double? height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SvgPicture.string(svg, width: width, height: height ?? width),
  );
}

/// Coo, the mama bird and guide.
class CooBird extends StatelessWidget {
  const CooBird({
    super.key,
    this.size = 120,
    this.acc = const {Accessory.bow},
    this.wave = false,
  });
  final double size;
  final Set<Accessory> acc;
  final bool wave;
  @override
  Widget build(BuildContext context) =>
      _Svg(_birdSvg(body: _coral, dark: _coralD, acc: acc, wave: wave), size);
}

/// Bo, the papa bird.
class BoBird extends StatelessWidget {
  const BoBird({super.key, this.size = 120, this.wave = false});
  final double size;
  final bool wave;
  @override
  Widget build(BuildContext context) => _Svg(
    _birdSvg(
      body: _teal,
      dark: _tealD,
      acc: const {Accessory.glasses},
      wave: wave,
    ),
    size,
  );
}

/// Pip, the child.
class PipBird extends StatelessWidget {
  const PipBird({
    super.key,
    this.size = 120,
    this.acc = const {},
    this.sleep = false,
    this.tuft = true,
    this.wave = false,
  });
  final double size;
  final Set<Accessory> acc;
  final bool sleep;
  final bool tuft;
  final bool wave;
  @override
  Widget build(BuildContext context) => _Svg(
    _birdSvg(
      body: _sun,
      dark: _sunD,
      acc: acc,
      sleep: sleep,
      tuft: tuft,
      wave: wave,
    ),
    size,
  );
}

class Egg extends StatelessWidget {
  const Egg({
    super.key,
    this.size = 90,
    this.cracked = false,
    this.peek = false,
  });
  final double size;
  final bool cracked;
  final bool peek;
  @override
  Widget build(BuildContext context) =>
      _Svg(_eggSvg(cracked: cracked, peek: peek), size);
}

class Nest extends StatelessWidget {
  const Nest({super.key, this.width = 220});
  final double width;
  @override
  Widget build(BuildContext context) => _Svg(_nestSvg, width, width * 0.32);
}

class CooLogo extends StatelessWidget {
  const CooLogo({super.key, this.size = 30});
  final double size;
  @override
  Widget build(BuildContext context) => _Svg(_logoSvg, size);
}

/// Pip as they look at each stage of the journey.
class StagePip extends StatelessWidget {
  const StagePip({super.key, required this.stage, this.size = 30});
  final StageId stage;
  final double size;

  @override
  Widget build(BuildContext context) => switch (stage) {
    StageId.planning => Egg(size: size),
    StageId.pregnancy => Egg(size: size, cracked: true),
    StageId.baby => PipBird(size: size, sleep: true, tuft: false),
    StageId.toddler => PipBird(size: size),
    StageId.preschool => PipBird(size: size, acc: const {Accessory.bow}),
    StageId.school => PipBird(size: size, acc: const {Accessory.bag}),
  };
}
