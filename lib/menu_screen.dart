import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'games/drawing/drawing_screen.dart';
import 'games/forbidden/forbidden_screen.dart';
import 'games/forehead/forehead_screen.dart';
import 'games/game_info.dart';
import 'games/goose/goose_screen.dart';
import 'games/hangman/hangman_screen.dart';
import 'games/impostor/impostor_screen.dart';
import 'games/mimes/mimes_screen.dart';
import 'games/one_word/one_word_screen.dart';
import 'games/riddle/riddle_screen.dart';
import 'games/forbidden/forbidden_words.dart';
import 'games/two_letters/two_letters_screen.dart';
import 'theme.dart';
import 'widgets/block.dart';
import 'widgets/game_card.dart';
import 'widgets/game_setup_screen.dart';
import 'words/word_stock.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  /// Opens the settings of a game; its start button opens the game. A game
  /// with no setting opens at once.
  void _setup(
    BuildContext context,
    GameInfo info,
    Widget Function(List<int> values) start, {
    List<GameSetting> settings = const [],
  }) {
    // The setup screen gets the words ready; with none, it is done here.
    if (info.words case final kind? when settings.isEmpty) {
      WordStock.shared.refill(kind);
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => settings.isEmpty
            ? start(const [])
            : GameSetupScreen(info: info, settings: settings, start: start),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = scaleOf(context, designHeight: 600);
    final cards = [
      GameCard(
        info: twoLettersInfo,
        scale: s,
        onTap: () =>
            _setup(context, twoLettersInfo, (_) => const TwoLettersScreen()),
      ),
      GameCard(
        info: mimesInfo,
        scale: s,
        onTap: () => _setup(
          context,
          mimesInfo,
          // One word a turn: 2 minutes is too long.
          settings: [
            timeSetting(initial: 60, choices: const [30, 60, 90]),
          ],
          (values) => MimesScreen(turnSeconds: values[0]),
        ),
      ),
      GameCard(
        info: foreheadInfo,
        scale: s,
        onTap: () => _setup(
          context,
          foreheadInfo,
          settings: [
            timeSetting(initial: 60, choices: const [60, 90, 120]),
          ],
          (values) => ForeheadScreen(turnSeconds: values[0]),
        ),
      ),
      GameCard(
        info: drawingInfo,
        scale: s,
        onTap: () => _setup(
          context,
          drawingInfo,
          settings: [
            // Drawing takes time: 30 s is too short.
            timeSetting(initial: 90, choices: const [60, 90, 120]),
          ],
          (values) => DrawingScreen(turnSeconds: values[0]),
        ),
      ),
      GameCard(
        info: forbiddenInfo,
        scale: s,
        onTap: () => _setup(
          context,
          forbiddenInfo,
          settings: [
            timeSetting(initial: 60),
            const GameSetting(
              label: 'Mots tabous',
              choices: forbiddenCountChoices,
              initial: 5,
            ),
          ],
          (values) => ForbiddenScreen(
            turnSeconds: values[0],
            forbiddenCount: values[1],
          ),
        ),
      ),
      GameCard(
        info: hangmanInfo,
        scale: s,
        onTap: () => _setup(context, hangmanInfo, (_) => const HangmanScreen()),
      ),
      GameCard(
        info: gooseInfo,
        scale: s,
        onTap: () => _setup(
          context,
          gooseInfo,
          settings: const [
            GameSetting(
              label: 'Joueurs par équipe',
              choices: [1, 2],
              names: ['1', 'Plusieurs'],
              initial: 2,
            ),
            GameSetting(
              label: 'Longueur de la course',
              choices: [28, 40, 54],
              names: ['Courte', 'Moyenne', 'Longue'],
              initial: 28,
            ),
          ],
          (values) => GooseScreen(alone: values[0] == 1, squares: values[1]),
        ),
      ),
      GameCard(
        info: impostorInfo,
        scale: s,
        onTap: () =>
            _setup(context, impostorInfo, (_) => const ImpostorScreen()),
      ),
      GameCard(
        info: riddleInfo,
        scale: s,
        onTap: () => _setup(context, riddleInfo, (_) => const RiddleScreen()),
      ),
      GameCard(
        info: oneWordInfo,
        scale: s,
        onTap: () => _setup(context, oneWordInfo, (_) => const OneWordScreen()),
      ),
    ];
    return PopScope(
      canPop: false,
      // Android only sends the app to the background with its back arrow.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) SystemNavigator.pop();
      },
      child: Scaffold(
        body: GameTable(
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 28 * s),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 28 * s),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 180 * s,
                          child: BlockButton(
                            label: 'Quitter',
                            icon: Icons.arrow_back_rounded,
                            fontSize: 22,
                            scale: s,
                            onPressed: SystemNavigator.pop,
                          ),
                        ),
                        SizedBox(width: 24 * s),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _TileTitle(scale: s),
                          ),
                        ),
                        // Keeps the title in the middle.
                        SizedBox(width: 204 * s),
                      ],
                    ),
                  ),
                  SizedBox(height: 10 * s),
                  Text(
                    'Choisissez un jeu',
                    style: appText(26 * s, weight: 600, color: AppColors.muted),
                  ),
                  SizedBox(height: 12 * s),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // On a tablet every card shows on two rows. On a
                        // small screen two rows would be too small to read:
                        // one row, and the last cards are a swipe away.
                        const rowHeight = GameCard.height + 34;
                        final rows =
                            constraints.maxHeight >= 2 * rowHeight * s * 0.75
                            ? 2
                            : 1;
                        final perRow = (cards.length / rows).ceil();
                        return Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.symmetric(horizontal: 20 * s),
                            child: FittedBox(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 12 * s),
                                child: Column(
                                  spacing: 26 * s,
                                  children: [
                                    for (var row = 0; row < rows; row++)
                                      Row(
                                        children: [
                                          for (final (index, card)
                                              in cards.indexed
                                                  .skip(row * perRow)
                                                  .take(perRow))
                                            _laid(index, card, s),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// A card laid by hand on the table: never quite straight nor in line.
  Widget _laid(int index, Widget card, double s) => Padding(
    padding: EdgeInsets.fromLTRB(
      18 * s,
      index.isOdd ? 10 * s : 0,
      18 * s,
      index.isOdd ? 0 : 10 * s,
    ),
    child: Transform.rotate(
      angle: const [-0.03, 0.015, -0.01, 0.02, -0.02][index % 5],
      child: card,
    ),
  );
}

/// The title, written with the letter tiles of the game box.
class _TileTitle extends StatelessWidget {
  const _TileTitle({required this.scale});

  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Semantics(
      header: true,
      label: 'Jeux en famille',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, letter) in 'JEUX EN FAMILLE'.split('').indexed)
            if (letter == ' ')
              SizedBox(width: 26 * s)
            else
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 3 * s),
                // Laid by hand: no tile is quite straight.
                child: Transform.rotate(
                  angle: const [-0.04, 0.03, -0.015, 0.05, 0.02][index % 5],
                  child: Block(
                    scale: s,
                    thickness: 6,
                    radius: 11,
                    child: SizedBox(
                      width: 58 * s,
                      height: 60 * s,
                      child: Center(
                        child: Text(
                          letter,
                          style: appText(
                            42 * s,
                            weight: 800,
                            color: AppColors.ink,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
