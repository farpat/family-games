import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../games/game_info.dart';
import '../theme.dart';
import 'goose_picture.dart';

/// The playing card of a game. The same card lies on the menu table and on
/// the setup screen, and flies from one to the other.
class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.info,
    required this.scale,
    this.onTap,
  });

  static const width = 220.0;
  static const height = 370.0;

  final GameInfo info;
  final double scale;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Hero(
      tag: info.title,
      child: SizedBox(
        width: width * s,
        height: height * s,
        // A flying card may be drawn at a size between both screens.
        child: FittedBox(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22 * s),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  offset: Offset(0, 6 * s),
                  blurRadius: 10 * s,
                ),
              ],
            ),
            child: Material(
              color: AppColors.text,
              borderRadius: BorderRadius.circular(22 * s),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Semantics(
                  button: onTap != null,
                  child: SizedBox(
                    width: width * s,
                    height: height * s,
                    child: Padding(
                      padding: EdgeInsets.all(12 * s),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(13 * s),
                            child: ColoredBox(
                              color: info.color,
                              child: SizedBox(
                                width: double.infinity,
                                height: 196 * s,
                                child: CustomPaint(painter: _Art(info.art)),
                              ),
                            ),
                          ),
                          SizedBox(height: 10 * s),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              info.title,
                              style: appText(
                                31 * s,
                                weight: 800,
                                color: AppColors.ink,
                                height: 1.1,
                              ),
                            ),
                          ),
                          SizedBox(height: 4 * s),
                          Expanded(
                            child: Center(
                              child: Text(
                                info.description,
                                textAlign: TextAlign.center,
                                style: appText(
                                  20 * s,
                                  weight: 600,
                                  color: AppColors.ink,
                                  height: 1.15,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The picture of a card, drawn in a square of 100 by 100.
class _Art extends CustomPainter {
  const _Art(this.art);

  final GameArt art;

  static const _ink = AppColors.ink;
  static const _paper = Color(0xFFFFFFFF);
  static const _red = Color(0xFFC93A40);

  Paint _line(double width, [Color color = _ink]) => Paint()
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;

  Paint _fill(Color color) => Paint()..color = color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide / 100;
    canvas.translate(
      (size.width - 100 * unit) / 2,
      (size.height - 100 * unit) / 2,
    );
    canvas.scale(unit);
    switch (art) {
      case GameArt.tiles:
        _tile(canvas, 'A', const Offset(35, 40), -0.16);
        _tile(canvas, 'M', const Offset(64, 62), 0.12);
      case GameArt.mime:
        _mime(canvas);
      case GameArt.drawing:
        _drawing(canvas);
      case GameArt.forbidden:
        _forbidden(canvas);
      case GameArt.hangman:
        _hangman(canvas);
      case GameArt.goose:
        _goose(canvas);
      case GameArt.forehead:
        _forehead(canvas);
      case GameArt.impostor:
        _impostor(canvas);
      case GameArt.riddle:
        _riddle(canvas);
      case GameArt.oneWord:
        _oneWord(canvas);
    }
  }

  void _oneWord(Canvas canvas) {
    // A speech bubble with one word, and a badge that says one.
    final bubble = RRect.fromLTRBR(10, 18, 82, 70, const Radius.circular(16));
    canvas.drawPath(
      Path()
        ..addRRect(bubble)
        ..moveTo(26, 68)
        ..lineTo(20, 88)
        ..lineTo(44, 68),
      _fill(_paper),
    );
    canvas.drawRRect(bubble, _line(4));
    _text(canvas, 'Mot', const Offset(46, 44), 26, _ink);
    canvas.drawCircle(const Offset(78, 22), 15, _fill(_red));
    _text(canvas, '1', const Offset(78, 22), 22, _paper);
  }

  void _text(
    Canvas canvas,
    String text,
    Offset center,
    double size,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: appText(size, weight: 800, color: color, height: 1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
    painter.dispose();
  }

  void _impostor(Canvas canvas) {
    // Three faces side by side, the middle one behind a mask.
    for (final x in [18.0, 82.0]) {
      canvas.drawCircle(Offset(x, 64), 15, _fill(_paper));
      canvas.drawCircle(Offset(x, 64), 15, _line(2.5));
      for (final eye in [-5.0, 5.0]) {
        canvas.drawCircle(Offset(x + eye, 62), 2.2, _fill(_ink));
      }
      canvas.drawLine(Offset(x - 4, 71), Offset(x + 4, 71), _line(2.5));
    }
    canvas.drawCircle(const Offset(50, 46), 25, _fill(_paper));
    canvas.drawCircle(const Offset(50, 46), 25, _line(2.5));
    canvas.drawPath(
      Path()
        ..moveTo(24, 35)
        ..quadraticBezierTo(50, 27, 76, 35)
        ..quadraticBezierTo(75, 52, 61, 51)
        ..quadraticBezierTo(50, 43, 39, 51)
        ..quadraticBezierTo(25, 52, 24, 35)
        ..close(),
      _fill(_ink),
    );
    for (final x in [38.0, 62.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 41), width: 11, height: 7),
        _fill(_paper),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(40, 58)
        ..quadraticBezierTo(52, 67, 61, 56),
      _line(3, _red),
    );
  }

  void _riddle(Canvas canvas) {
    // A question mark in a speech bubble.
    canvas.drawPath(
      Path()
        ..addRRect(RRect.fromLTRBR(10, 12, 90, 76, const Radius.circular(18)))
        ..moveTo(30, 74)
        ..lineTo(24, 92)
        ..lineTo(46, 74),
      _fill(_paper),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(10, 12, 90, 76, const Radius.circular(18)),
      _line(4),
    );
    canvas.drawPath(
      Path()
        ..moveTo(40, 34)
        ..quadraticBezierTo(40, 24, 50, 24)
        ..quadraticBezierTo(60, 24, 60, 33)
        ..quadraticBezierTo(60, 41, 50, 45)
        ..lineTo(50, 52),
      _line(6, _red),
    );
    canvas.drawCircle(const Offset(50, 63), 4, _fill(_red));
  }

  void _tile(Canvas canvas, String letter, Offset center, double angle) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final shape = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 44, height: 44),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      shape.shift(const Offset(0, 5)),
      _fill(const Color(0xFF8A5E48)),
    );
    canvas.drawRRect(shape, _fill(_paper));
    final text = TextPainter(
      text: TextSpan(
        text: letter,
        style: appText(34, weight: 800, color: _ink, height: 1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, Offset(-text.width / 2, -text.height / 2));
    text.dispose();
    canvas.restore();
  }

  void _mime(Canvas canvas) {
    // Striped shirt.
    final shirt = Path()
      ..moveTo(18, 104)
      ..quadraticBezierTo(22, 80, 50, 80)
      ..quadraticBezierTo(78, 80, 82, 104)
      ..close();
    canvas.drawPath(shirt, _fill(_paper));
    canvas.save();
    canvas.clipPath(shirt);
    for (final y in [87.0, 95.0]) {
      canvas.drawLine(Offset(10, y), Offset(90, y), _line(4));
    }
    canvas.restore();
    canvas.drawCircle(const Offset(50, 52), 29, _fill(_paper));
    canvas.drawCircle(const Offset(50, 52), 29, _line(2.5));
    // Beret.
    final beret = Path()
      ..moveTo(20, 36)
      ..quadraticBezierTo(14, 10, 52, 12)
      ..quadraticBezierTo(90, 12, 80, 36)
      ..quadraticBezierTo(50, 24, 20, 36)
      ..close();
    canvas.drawPath(beret, _fill(_ink));
    canvas.drawLine(const Offset(52, 13), const Offset(55, 6), _line(3.5));
    for (final x in [39.0, 61.0]) {
      canvas.drawLine(Offset(x, 42), Offset(x, 60), _line(2));
      canvas.drawCircle(Offset(x, 51), 4, _fill(_ink));
    }
    canvas.drawPath(
      Path()
        ..moveTo(41, 66)
        ..quadraticBezierTo(50, 75, 59, 66)
        ..quadraticBezierTo(50, 69, 41, 66)
        ..close(),
      _line(2.5, _red)..style = PaintingStyle.fill,
    );
  }

  void _drawing(Canvas canvas) {
    canvas.save();
    canvas.translate(47, 52);
    canvas.rotate(-0.07);
    canvas.drawRect(const Rect.fromLTRB(-36, -32, 36, 34), _fill(_paper));
    final pen = _line(3);
    // A child's house and its sun.
    canvas.drawPath(
      Path()
        ..moveTo(-22, 26)
        ..lineTo(-22, 2)
        ..lineTo(-4, -14)
        ..lineTo(14, 2)
        ..lineTo(14, 26)
        ..close(),
      pen,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-9, 26)
        ..lineTo(-9, 12)
        ..lineTo(1, 12)
        ..lineTo(1, 26),
      _line(3, _red),
    );
    canvas.drawCircle(
      const Offset(23, -20),
      5,
      _line(3, const Color(0xFFB87400)),
    );
    canvas.restore();
    // Pencil.
    canvas.save();
    canvas.translate(64, 80);
    canvas.rotate(-0.75);
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(9, -5.5)
        ..lineTo(9, 5.5)
        ..close(),
      _fill(_ink),
    );
    canvas.drawRect(
      const Rect.fromLTRB(9, -5.5, 36, 5.5),
      _fill(const Color(0xFF6B4BA3)),
    );
    canvas.drawRect(const Rect.fromLTRB(36, -5.5, 42, 5.5), _fill(_red));
    canvas.restore();
  }

  void _forbidden(Canvas canvas) {
    final bubble = Path()
      ..addRRect(RRect.fromLTRBR(12, 14, 88, 72, const Radius.circular(14)))
      ..moveTo(28, 70)
      ..lineTo(24, 90)
      ..lineTo(48, 70)
      ..close();
    canvas.drawPath(bubble, _fill(_paper));
    // Words of the bubble, struck out.
    for (final (y, right) in [(30.0, 70.0), (43.0, 76.0), (56.0, 58.0)]) {
      canvas.drawLine(Offset(25, y), Offset(right, y), _line(6));
    }
    canvas.drawCircle(const Offset(68, 66), 22, _fill(_paper));
    canvas.drawCircle(const Offset(68, 66), 18, _line(7, _red));
    canvas.drawLine(const Offset(56, 54), const Offset(80, 78), _line(7, _red));
  }

  void _goose(Canvas canvas) {
    canvas.save();
    canvas.translate(0, 4);
    canvas.scale(0.82);
    GoosePicture.draw(canvas);
    canvas.restore();
    // A die that shows two.
    canvas.save();
    canvas.translate(79, 79);
    canvas.rotate(0.2);
    final die = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 30, height: 30),
      const Radius.circular(7),
    );
    canvas.drawRRect(
      die.shift(const Offset(0, 4)),
      _fill(const Color(0xFF8A5E48)),
    );
    canvas.drawRRect(die, _fill(_paper));
    canvas.drawCircle(const Offset(-7, -7), 3.2, _fill(_ink));
    canvas.drawCircle(const Offset(7, 7), 3.2, _fill(_ink));
    canvas.restore();
  }

  void _forehead(Canvas canvas) {
    // A child's face, the phone on its forehead.
    for (final x in [21.0, 79.0]) {
      canvas.drawCircle(Offset(x, 62), 7, _fill(_paper));
      canvas.drawCircle(Offset(x, 62), 7, _line(2.5));
    }
    canvas.drawCircle(const Offset(50, 60), 30, _fill(_paper));
    canvas.drawCircle(const Offset(50, 60), 30, _line(2.5));
    for (final x in [39.0, 61.0]) {
      canvas.drawCircle(Offset(x, 63), 3.5, _fill(_ink));
    }
    canvas.drawPath(
      Path()
        ..moveTo(39, 73)
        ..quadraticBezierTo(50, 84, 61, 73),
      _line(3, _red),
    );
    canvas.save();
    canvas.translate(50, 36);
    canvas.rotate(-0.06);
    final phone = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 62, height: 34),
      const Radius.circular(6),
    );
    canvas.drawRRect(phone, _fill(_ink));
    canvas.drawRRect(phone.deflate(3.5), _fill(AppColors.peach));
    final mark = TextPainter(
      text: TextSpan(
        text: '?',
        style: appText(25, weight: 800, color: _ink, height: 1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    mark.paint(canvas, Offset(-mark.width / 2, -mark.height / 2));
    mark.dispose();
    canvas.restore();
  }

  void _hangman(Canvas canvas) {
    final wood = _line(5);
    canvas.drawPath(
      Path()
        ..moveTo(14, 74)
        ..lineTo(46, 74)
        ..moveTo(26, 74)
        ..lineTo(26, 12)
        ..lineTo(64, 12)
        ..lineTo(64, 20)
        ..moveTo(26, 28)
        ..lineTo(40, 12),
      wood,
    );
    final man = _line(3.5);
    canvas.drawCircle(const Offset(64, 28), 8, _fill(_paper));
    canvas.drawCircle(const Offset(64, 28), 8, man);
    canvas.drawPath(
      Path()
        ..moveTo(64, 36)
        ..lineTo(64, 54)
        ..moveTo(53, 47)
        ..lineTo(64, 41)
        ..lineTo(75, 47)
        ..moveTo(55, 68)
        ..lineTo(64, 54)
        ..lineTo(73, 68),
      man,
    );
    for (var i = 0; i < 5; i++) {
      canvas.drawLine(
        Offset(12.0 + i * 16, 90),
        Offset(22.0 + i * 16, 90),
        _line(4),
      );
    }
  }

  @override
  bool shouldRepaint(_Art old) => old.art != art;
}

/// The cloth under the cards, lit from above: green, or the colour of the
/// team that plays.
class GameTable extends StatelessWidget {
  const GameTable({
    super.key,
    required this.child,
    this.color = AppColors.felt,
  });

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          radius: sqrt2 / 1.5,
          colors: [color, Color.lerp(color, Colors.black, 0.4)!],
        ),
      ),
      child: SizedBox.expand(child: child),
    );
  }
}
