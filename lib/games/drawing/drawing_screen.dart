import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../game_info.dart';
import '../turns/turn_game.dart';
import '../turns/turn_game_screen.dart';
import '../turns/word_banks.dart';
import 'drawing_canvas.dart';

class DrawingScreen extends StatelessWidget {
  const DrawingScreen({super.key, this.turnSeconds = 90, this.game});

  /// Time of a turn, chosen on the setup screen.
  final int turnSeconds;

  /// Injected by tests.
  final TurnGame? game;

  @override
  Widget build(BuildContext context) {
    return TurnGameScreen(
      info: drawingInfo,
      bank: drawingWords,
      turnSeconds: turnSeconds,
      clockInBand: true,
      game: game,
      playArea: (context, game, s) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Thème : ',
                  style: appText(28 * s, weight: 500, color: AppColors.muted),
                ),
                TextSpan(text: game.theme, style: appText(28 * s, weight: 800)),
                TextSpan(
                  text: '   Sans lettres ni chiffres !',
                  style: appText(22 * s, weight: 500, color: AppColors.faint),
                ),
              ],
            ),
          ),
          SizedBox(height: 12 * s),
          // A new sheet for each word.
          Expanded(
            child: DrawingCanvas(key: ValueKey(game.word), scale: s),
          ),
        ],
      ),
    );
  }
}
