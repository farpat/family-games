import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../games/game_info.dart';
import '../theme.dart';
import 'paper_card.dart';

/// The secret word on its card: what to do with it, its theme, the word.
/// The card turns over when it comes on screen.
class WordCard extends StatelessWidget {
  const WordCard({
    super.key,
    required this.info,
    required this.theme,
    required this.word,
    required this.scale,
    this.detail,
  });

  final GameInfo info;
  final String theme;
  final String word;
  final double scale;

  /// More for the player, under the word (forbidden words).
  final Widget? detail;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return TweenAnimationBuilder<double>(
      // A new word is a new card.
      key: ValueKey(word),
      tween: Tween(begin: 1, end: 0),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 260),
      curve: Curves.easeOut,
      builder: (context, turn, child) => Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0008)
          ..rotateY(turn * pi / 2),
        child: child,
      ),
      child: PaperCard(
        scale: s,
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ColoredBox(
                color: info.color,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 36 * s,
                    vertical: 12 * s,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(info.icon, size: 36 * s, color: AppColors.ink),
                      SizedBox(width: 12 * s),
                      Text(
                        info.task,
                        style: appText(
                          32 * s,
                          weight: 800,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(48 * s, 18 * s, 48 * s, 28 * s),
                child: Column(
                  children: [
                    if (theme.isNotEmpty)
                      Text(
                        'Thème : $theme',
                        style: appText(
                          26 * s,
                          weight: 600,
                          color: AppColors.inkMuted,
                        ),
                      ),
                    Text(
                      word,
                      textAlign: TextAlign.center,
                      style: appText(
                        92 * s,
                        weight: 800,
                        color: AppColors.ink,
                        height: 1.1,
                      ),
                    ),
                    if (detail case final detail?) ...[
                      SizedBox(height: 14 * s),
                      detail,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A word card face down: the colour of the game, its icon in the middle.
class CardBack extends StatelessWidget {
  const CardBack({super.key, required this.info, required this.scale});

  final GameInfo info;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return PaperCard(
      scale: s,
      padding: EdgeInsets.all(12 * s),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16 * s),
        child: ColoredBox(
          color: info.color,
          child: SizedBox(
            width: 210 * s,
            height: 300 * s,
            child: CustomPaint(
              painter: _Lattice(
                color: AppColors.ink.withValues(alpha: 0.16),
                step: 26 * s,
                width: 3 * s,
              ),
              child: Center(
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.paper,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20 * s),
                    child: Icon(info.icon, size: 64 * s, color: AppColors.ink),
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

/// The crossed lines on the back of a playing card.
class _Lattice extends CustomPainter {
  const _Lattice({
    required this.color,
    required this.step,
    required this.width,
  });

  final Color color;
  final double step;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width;
    for (var x = -size.height; x < size.width; x += step) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        paint,
      );
      canvas.drawLine(
        Offset(x + size.height, 0),
        Offset(x, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Lattice old) =>
      old.color != color || old.step != step || old.width != width;
}
