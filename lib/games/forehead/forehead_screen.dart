import 'package:material_ui/material_ui.dart';

import '../game_info.dart';
import '../turns/turn_game.dart';
import '../turns/turn_game_screen.dart';
import 'forehead_pages.dart';
import 'forehead_words.dart';

/// One player wears the phone on the forehead, the team answers the questions
/// by yes or no.
class ForeheadScreen extends StatelessWidget {
  const ForeheadScreen({super.key, this.turnSeconds = 60, this.game});

  /// Time of a turn, chosen on the setup screen.
  final int turnSeconds;

  /// Injected by tests.
  final TurnGame? game;

  @override
  Widget build(BuildContext context) {
    return TurnGameScreen(
      info: foreheadInfo,
      bank: foreheadWords,
      turnSeconds: turnSeconds,
      // The player turns their back to the TV, and the team reads it there.
      hiddenFromTv: false,
      themeForTeam: false,
      readyLabel: 'C\'est parti',
      secretPage: (context, game, scale) =>
          ForeheadWait(game: game, scale: scale),
      playingPage: (context, game, clock, scale) =>
          ForeheadPlay(game: game, clock: clock, scale: scale),
      game: game,
    );
  }
}
