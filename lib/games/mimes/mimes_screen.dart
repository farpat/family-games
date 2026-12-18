import 'package:material_ui/material_ui.dart';

import '../game_info.dart';
import '../turns/turn_game.dart';
import '../turns/turn_game_screen.dart';
import '../turns/word_banks.dart';

class MimesScreen extends StatelessWidget {
  const MimesScreen({super.key, this.turnSeconds = 60, this.game});

  /// Time of a turn, chosen on the setup screen.
  final int turnSeconds;

  /// Injected by tests.
  final TurnGame? game;

  @override
  Widget build(BuildContext context) {
    return TurnGameScreen(
      info: mimesInfo,
      bank: mimeWords,
      turnSeconds: turnSeconds,
      showWord: true,
      showsTheme: true,
      game: game,
    );
  }
}
