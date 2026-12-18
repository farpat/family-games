import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'block.dart';
import 'paper_card.dart';

/// One button per player.
class NameGrid extends StatelessWidget {
  const NameGrid({
    super.key,
    required this.names,
    required this.scale,
    required this.onPick,
  });

  final List<String> names;
  final double scale;
  final void Function(int player) onPick;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return SizedBox(
      width: 1040 * s,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 18 * s,
        runSpacing: 14 * s,
        children: [
          for (final (index, name) in names.indexed)
            BlockButton(
              label: name,
              color: AppColors.paper,
              fontSize: 34,
              scale: s,
              onPressed: () => onPick(index),
            ),
        ],
      ),
    );
  }
}

/// The points of every player, the best first.
class PlayerScores extends StatelessWidget {
  const PlayerScores({
    super.key,
    required this.names,
    required this.scores,
    required this.scale,
  });

  final List<String> names;
  final List<int> scores;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final order = [for (var i = 0; i < names.length; i++) i]
      ..sort((a, b) => scores[b].compareTo(scores[a]));
    return SizedBox(
      width: 1040 * s,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 16 * s,
        runSpacing: 14 * s,
        children: [
          // Big: everyone looks at the ranking from their seat.
          for (final player in order)
            PaperCard(
              scale: s,
              radius: 16,
              padding: EdgeInsets.symmetric(
                horizontal: 24 * s,
                vertical: 10 * s,
              ),
              child: Text(
                '${names[player]} : ${scores[player]}',
                style: appText(38 * s, weight: 800, color: AppColors.ink),
              ),
            ),
        ],
      ),
    );
  }
}
