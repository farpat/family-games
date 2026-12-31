import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The word the phone heard and what it thinks of it. The players have the
/// last word.
class HeardWord extends StatelessWidget {
  const HeardWord({
    super.key,
    required this.word,
    required this.isRight,
    required this.scale,
  });

  final String word;

  /// Null when the phone does not know: no badge.
  final bool? isRight;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('« $word »', style: appText(48 * s, weight: 800)),
        SizedBox(width: 16 * s),
        SizedBox.square(
          dimension: 48 * s,
          child: switch (isRight) {
            null => null,
            true => _Badge(
              icon: Icons.check_rounded,
              label: 'Mot juste',
              color: AppColors.ink,
              scale: s,
            ),
            false => _Badge(
              icon: Icons.close_rounded,
              label: 'Mot faux',
              color: AppColors.alert,
              scale: s,
            ),
          },
        ),
      ],
    );
  }
}

/// On a paper disc: red cannot be seen on the colors of the teams.
class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.label,
    required this.color,
    required this.scale,
  });

  final IconData icon;
  final String label;
  final Color color;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.paper,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 40 * scale, color: color, semanticLabel: label),
      ),
    );
  }
}
