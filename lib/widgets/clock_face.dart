import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A kitchen timer: the coloured part shrinks with the time left.
/// The phone and the TV share it.
class ClockFace extends StatelessWidget {
  const ClockFace({
    super.key,
    required this.left,
    required this.secondsLeft,
    required this.size,
  });

  /// Part of the time left, from 1 to 0.
  final double left;
  final int secondsLeft;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hurry = secondsLeft <= 10;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _Dial(
          left: left,
          color: hurry ? AppColors.alert : AppColors.peach,
        ),
        child: Center(
          // A paper disc keeps the number readable on any part of the dial.
          child: Container(
            width: size * 0.56,
            height: size * 0.56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.paper,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$secondsLeft',
              style: appText(
                size * 0.34,
                weight: 800,
                height: 1,
                color: hurry ? AppColors.alert : AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Dial extends CustomPainter {
  const _Dial({required this.left, required this.color});

  final double left;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    canvas.drawCircle(center, radius, Paint()..color = AppColors.ink);
    canvas.drawCircle(center, radius * 0.95, Paint()..color = AppColors.paper);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.84),
      -pi / 2,
      2 * pi * left,
      true,
      Paint()..color = color,
    );
    final mark = Paint()
      ..color = AppColors.ink
      ..strokeWidth = radius * 0.035;
    for (var i = 0; i < 12; i++) {
      final way = Offset.fromDirection(i * pi / 6);
      canvas.drawLine(
        center + way * radius * 0.84,
        center + way * radius * 0.95,
        mark,
      );
    }
  }

  @override
  bool shouldRepaint(_Dial old) => old.left != left || old.color != color;
}
