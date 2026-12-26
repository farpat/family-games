import 'package:material_ui/material_ui.dart';

import '../games/team.dart';
import 'buzzer.dart';
import 'team_score.dart';

/// The band of a team on a buzzer game: its score on top, its buzzer below.
class BuzzerPanel extends StatelessWidget {
  const BuzzerPanel({
    super.key,
    required this.team,
    required this.score,
    required this.onAdd,
    required this.onRemove,
    required this.onBuzz,
    required this.scale,
    required this.edge,
    this.otherTeamBuzzed = false,
    this.waiting = false,
    this.countdown,
  });

  final Team team;
  final int score;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final VoidCallback onBuzz;
  final double scale;

  /// Margin kept free on the screen edge side of the band.
  final double edge;

  /// The band fades while the other team has the hand.
  final bool otherTeamBuzzed;

  /// The buzzer fades while it cannot be used.
  final bool waiting;

  /// Progress of the answer time after this team buzzed, from 0 to 1.
  final double? countdown;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final insets = MediaQuery.paddingOf(context);
    final outer = edge + 30 * s;
    return AnimatedOpacity(
      // The score stays easy to read.
      opacity: otherTeamBuzzed ? 0.7 : 1,
      duration: const Duration(milliseconds: 150),
      child: Container(
        width: 200 * s + 30 * s + outer,
        color: team.band,
        child: Padding(
          padding: EdgeInsets.only(
            left: team == Team.blue ? outer : 30 * s,
            right: team == Team.red ? outer : 30 * s,
            top: insets.top + 32 * s,
            bottom: insets.bottom + 32 * s,
          ),
          child: Column(
            children: [
              TeamScore(
                team: team,
                score: score,
                onAdd: onAdd,
                onRemove: onRemove,
                scale: s,
              ),
              Expanded(
                child: Center(
                  child: AnimatedOpacity(
                    opacity: waiting ? 0.55 : 1,
                    duration: const Duration(milliseconds: 200),
                    child: Buzzer(
                      team: team,
                      scale: s,
                      countdown: countdown,
                      onBuzz: onBuzz,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
