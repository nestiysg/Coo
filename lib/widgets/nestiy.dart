import 'package:flutter/widgets.dart';

/// Nestiy, the mascot of the Nestiy apps, as Bramble (a dusty-lavender pygmy hedgehog; owner's
/// approval, 21 Dec 2026). Always called "Nestiy" where a name is shown. The pictures are the
/// approved 768 px poses from nestiy.com Admin > Mascot (masters in the WebSite repo's
/// `brand/bramble/`), copied to `assets/nestiy/<pose>.webp`. Add a pose by copying another approved
/// picture; never redraw the character.
enum NestiyPose {
  front,
  hello,
  thinking,
  idea,
  celebrate,
  sleeping,
  pointing,
  talking,
  wink,
  flying,
  working,
  oops,
  travel,
  rest,
  listening,
  generic,
  party,

  // Coo's own poses (website v284, approved by the owner in Admin > Mascot, Dec 2026).
  cooHeart('coo-heart'),
  cooEgg('coo-egg'),
  cooBottle('coo-bottle'),
  cooBlocks('coo-blocks'),
  cooCrayon('coo-crayon'),
  cooSchoolbag('coo-schoolbag'),
  cooCheckup('coo-checkup'),
  cooSticker('coo-sticker'),
  cooRuler('coo-ruler'),
  cooFolder('coo-folder');

  const NestiyPose([this.file]);
  final String? file;

  String get asset => 'assets/nestiy/${file ?? name}.webp';
}

/// Tests turn this off so screens can settle (the hover repeats for ever).
bool cooMotion = true;

/// Nestiy in a pose. [float] adds a gentle hover (off when the phone asks for reduced motion).
class NestiyImage extends StatefulWidget {
  const NestiyImage(
    this.pose, {
    super.key,
    this.size = 120,
    this.float = false,
  });

  final NestiyPose pose;
  final double size;
  final bool float;

  @override
  State<NestiyImage> createState() => _NestiyImageState();
}

class _NestiyImageState extends State<NestiyImage>
    with SingleTickerProviderStateMixin {
  AnimationController? _hover;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate =
        cooMotion && widget.float && !MediaQuery.of(context).disableAnimations;
    if (animate && _hover == null) {
      _hover = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2400),
      )..repeat(reverse: true);
    } else if (!animate && _hover != null) {
      _hover!.dispose();
      _hover = null;
    }
  }

  @override
  void dispose() {
    _hover?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      widget.pose.asset,
      width: widget.size,
      height: widget.size,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      semanticLabel: 'Nestiy',
    );
    final hover = _hover;
    if (hover == null) return image;
    return AnimatedBuilder(
      animation: hover,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -6 * Curves.easeInOut.transform(hover.value)),
        child: child,
      ),
      child: image,
    );
  }
}
