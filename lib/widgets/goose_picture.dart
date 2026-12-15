import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A white goose, drawn in a square of 100 by 100.
class GoosePicture extends CustomPainter {
  const GoosePicture();

  static const _beak = Color(0xFFE08A2E);

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide / 100;
    canvas.save();
    canvas.translate(
      (size.width - 100 * unit) / 2,
      (size.height - 100 * unit) / 2,
    );
    canvas.scale(unit);
    draw(canvas);
    canvas.restore();
  }

  static void draw(Canvas canvas) {
    final ink = Paint()
      ..color = AppColors.ink
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final beak = Paint()..color = _beak;
    final legs = Paint()
      ..color = _beak
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final x in [42.0, 56.0]) {
      canvas.drawLine(Offset(x, 78), Offset(x, 92), legs);
      canvas.drawLine(Offset(x, 92), Offset(x + 8, 92), legs);
    }
    final bill = Path()
      ..moveTo(77, 16)
      ..lineTo(94, 23)
      ..lineTo(77, 28)
      ..close();
    canvas.drawPath(bill, beak);
    canvas.drawPath(bill, ink);
    // Tail, back, neck, head, breast and belly in one line.
    final body = Path()
      ..moveTo(6, 44)
      ..quadraticBezierTo(30, 56, 50, 47)
      ..quadraticBezierTo(62, 42, 58, 24)
      ..quadraticBezierTo(57, 8, 69, 8)
      ..quadraticBezierTo(81, 9, 79, 24)
      ..quadraticBezierTo(76, 34, 80, 50)
      ..quadraticBezierTo(82, 80, 48, 80)
      ..quadraticBezierTo(16, 80, 6, 44)
      ..close();
    canvas.drawPath(body, Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawPath(body, ink);
    // Wing.
    canvas.drawPath(
      Path()
        ..moveTo(28, 60)
        ..quadraticBezierTo(44, 74, 62, 58),
      ink,
    );
    canvas.drawCircle(
      const Offset(70, 19),
      2.6,
      Paint()..color = AppColors.ink,
    );
  }

  @override
  bool shouldRepaint(GoosePicture old) => false;
}
