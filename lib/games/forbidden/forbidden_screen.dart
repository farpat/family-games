import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../game_info.dart';
import '../turns/turn_game.dart';
import '../turns/turn_game_screen.dart';
import 'forbidden_words.dart';

/// Make the team guess a word without saying its forbidden words.
class ForbiddenScreen extends StatelessWidget {
  const ForbiddenScreen({
    super.key,
    this.turnSeconds = 60,
    this.forbiddenCount = 5,
    this.game,
  });

  /// Time of a turn, chosen on the setup screen.
  final int turnSeconds;

  /// Number of forbidden words of each word, chosen on the setup screen.
  final int forbiddenCount;

  /// Injected by tests.
  final TurnGame? game;

  @override
  Widget build(BuildContext context) {
    return TurnGameScreen(
      info: forbiddenInfo,
      bank: forbiddenWords,
      turnSeconds: turnSeconds,
      chainWords: true,
      showWord: true,
      game: game,
      secretDetail: (context, game, s) => _ForbiddenList(
        words: forbiddenFor(game.theme, game.word, count: forbiddenCount),
        scale: s,
      ),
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
                'Ni le mot, ni ses mots tabous !',
                style: appText(30 * s, weight: 500, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ForbiddenList extends StatelessWidget {
  const _ForbiddenList({required this.words, required this.scale});

  final List<String> words;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    const red = Color(0xFFE89A9F);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.block_rounded, size: 36 * s, color: red),
        for (final word in words)
          Padding(
            padding: EdgeInsets.only(left: 14 * s),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 22 * s,
                vertical: 10 * s,
              ),
              decoration: ShapeDecoration(
                shape: StadiumBorder(
                  side: BorderSide(color: red, width: 2 * s),
                ),
              ),
              child: Text(
                word,
                style: appText(30 * s, weight: 700, color: red),
              ),
            ),
          ),
      ],
    );
  }
}
