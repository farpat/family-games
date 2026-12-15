import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../games/team.dart';
import '../sounds.dart';
import '../theme.dart';
import 'paper_card.dart';

/// A team name, its score and the -/+ buttons to fix it by hand.
class TeamScore extends StatelessWidget {
  const TeamScore({
    super.key,
    required this.team,
    required this.score,
    required this.onAdd,
    required this.onRemove,
    required this.scale,
  });

  final Team team;
  final int score;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(team.name, style: appText(24 * s)),
        SizedBox(height: 8 * s),
        PaperCard(
          scale: s,
          radius: 18,
          child: SizedBox(
            width: 168 * s,
            height: 116 * s,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$score',
                style: appText(
                  100 * s,
                  weight: 800,
                  height: 1.1,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 12 * s),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ScoreButton(
              icon: Icons.remove_rounded,
              label: 'Retirer un point, ${team.name}',
              scale: s,
              onPressed: onRemove,
            ),
            SizedBox(width: 16 * s),
            _ScoreButton(
              icon: Icons.add_rounded,
              label: 'Ajouter un point, ${team.name}',
              scale: s,
              onPressed: () {
                Sound.found.play();
                onAdd();
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _ScoreButton extends StatelessWidget {
  const _ScoreButton({
    required this.icon,
    required this.label,
    required this.scale,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final double scale;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // 44 px is the smallest comfortable touch target, even on a phone.
    final size = max(64 * scale, 44.0);
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.wood,
        shape: CircleBorder(
          side: BorderSide(
            color: AppColors.woodEdge,
            width: max(2 * scale, 1.5),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, size: size * 0.55, color: AppColors.text),
          ),
        ),
      ),
    );
  }
}
