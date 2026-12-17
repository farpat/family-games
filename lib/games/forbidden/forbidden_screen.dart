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
      foulLabel: 'Mot tabou dit',
      showWord: true,
      game: game,
      secretDetail: (context, game, s) => _ForbiddenList(
        words: game.forbidden.isEmpty
            ? forbiddenFor(game.theme, game.word, count: forbiddenCount)
            : game.forbidden.take(forbiddenCount).toList(),
        scale: s,
      ),
      themeForTeam: false,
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.block_rounded, size: 40 * s, color: AppColors.alert),
        for (final word in words)
          Padding(
            padding: EdgeInsets.only(left: 14 * s),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 22 * s,
                vertical: 10 * s,
              ),
              decoration: BoxDecoration(
                color: AppColors.alert,
                borderRadius: BorderRadius.circular(12 * s),
              ),
              child: Text(word, style: appText(30 * s, weight: 700)),
            ),
          ),
      ],
    );
  }
}
