import 'package:material_ui/material_ui.dart';

/// Coo's Baby tab icon: a swaddled baby with a curl of hair, drawn at the weight of Material's
/// outlined icons. [filled] draws the chosen-tab version.
class SwaddledBabyIcon extends StatelessWidget {
  const SwaddledBabyIcon({
    super.key,
    required this.color,
    this.size = 24,
    this.filled = false,
  });
  final Color color;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _BabyPainter(color, filled)),
  );
}

class _BabyPainter extends CustomPainter {
  _BabyPainter(this.color, this.filled);
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 24;
    canvas.scale(k);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;

    // A swaddled baby: the blanket wraps the whole body like a cocoon, with the sleeping face
    // peeking out at the top and the blanket's fold across the middle.
    final cocoon = RRect.fromLTRBR(
      4.8,
      2.2,
      19.2,
      22.4,
      const Radius.circular(7.2),
    );
    const face = Offset(12, 8.7);
    final eyes = Path()
      ..moveTo(9.7, 8.6)
      ..quadraticBezierTo(10.5, 9.6, 11.2, 8.6)
      ..moveTo(12.8, 8.6)
      ..quadraticBezierTo(13.5, 9.6, 14.3, 8.6);
    final fold = Path()
      ..moveTo(5.4, 15.2)
      ..quadraticBezierTo(12.4, 14.4, 18.6, 18.8);
    final thin = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    final clear = Paint()..blendMode = BlendMode.clear;

    if (filled) {
      canvas.saveLayer(const Rect.fromLTWH(0, 0, 24, 24), Paint());
      canvas.drawRRect(cocoon, fill);
      canvas.drawCircle(face, 4.3, clear);
      canvas.drawPath(
        fold,
        Paint()
          ..blendMode = BlendMode.clear
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
      canvas.drawPath(eyes, thin);
    } else {
      canvas.drawRRect(cocoon.deflate(0.4), line);
      canvas.drawCircle(face, 4.2, line);
      canvas.drawPath(eyes, thin);
      canvas.drawPath(fold, line);
    }
  }

  @override
  bool shouldRepaint(_BabyPainter old) =>
      old.color != color || old.filled != filled;
}
