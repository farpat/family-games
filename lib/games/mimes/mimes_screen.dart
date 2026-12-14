import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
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
      game: game,
      playArea: (context, game, s) => Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              Text(
                'THÈME',
                style: appText(
                  28 * s,
                  color: AppColors.muted,
                  letterSpacing: 4 * s,
                ),
              ),
              SizedBox(height: 8 * s),
              Text(game.theme, style: appText(110 * s, weight: 800)),
              SizedBox(height: 8 * s),
              Text(
                'Sans parler, sans montrer du doigt !',
                style: appText(30 * s, weight: 500, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
