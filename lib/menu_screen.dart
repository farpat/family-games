import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'games/drawing/drawing_screen.dart';
import 'games/forbidden/forbidden_screen.dart';
import 'games/game_info.dart';
import 'games/hangman/hangman_screen.dart';
import 'games/mimes/mimes_screen.dart';
import 'games/forbidden/forbidden_words.dart';
import 'games/two_letters/two_letters_screen.dart';
import 'theme.dart';
import 'widgets/game_setup_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  /// Opens the settings of a game; its start button opens the game.
  void _setup(
    BuildContext context,
    GameInfo info,
    Widget Function(List<int> values) start, {
    List<GameSetting> settings = const [],
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            GameSetupScreen(info: info, settings: settings, start: start),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = scaleOf(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 72 * s, vertical: 56 * s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Jeux en famille',
                style: appText(72 * s, weight: 800, height: 1),
              ),
              SizedBox(height: 8 * s),
              Text(
                'Choisissez un jeu',
                style: appText(26 * s, weight: 500, color: AppColors.muted),
              ),
              SizedBox(height: 40 * s),
              Expanded(
                child: _Grid(
                  gap: 28 * s,
                  children: [
                    _GameCard(
                      info: twoLettersInfo,
                      scale: s,
                      onTap: () => _setup(
                        context,
                        twoLettersInfo,
                        (_) => const TwoLettersScreen(),
                      ),
                    ),
                    _GameCard(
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
                    _GameCard(
                      info: drawingInfo,
                      scale: s,
                      onTap: () => _setup(
                        context,
                        drawingInfo,
                        settings: [timeSetting(initial: 90)],
                        (values) => DrawingScreen(turnSeconds: values[0]),
                      ),
                    ),
                    _GameCard(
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
                    _GameCard(
                      info: hangmanInfo,
                      scale: s,
                      onTap: () => _setup(
                        context,
                        hangmanInfo,
                        (_) => const HangmanScreen(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cards two by two, three by three past 4 games, every cell the same size.
class _Grid extends StatelessWidget {
  const _Grid({required this.gap, required this.children});

  final double gap;
  final List<Widget> children;

  int get _columns => children.length <= 4 ? 2 : 3;

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (var i = 0; i < children.length; i += _columns)
        children.sublist(i, min(i + _columns, children.length)),
    ];
    return Column(
      children: [
        for (final (index, row) in rows.indexed) ...[
          if (index > 0) SizedBox(height: gap),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (column, card) in row.indexed) ...[
                  if (column > 0) SizedBox(width: gap),
                  Expanded(child: card),
                ],
                for (var empty = row.length; empty < _columns; empty++) ...[
                  SizedBox(width: gap),
                  const Spacer(),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// A game: its icon, its name and what to do, all in its colour.
class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.info,
    required this.scale,
    required this.onTap,
  });

  final GameInfo info;
  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    const ink = Color(0xFF1C1F2B);
    return Material(
      color: info.color,
      borderRadius: BorderRadius.circular(32 * s),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(28 * s),
          // Shrinks on a short phone instead of overflowing.
          child: LayoutBuilder(
            builder: (context, box) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: box.maxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(info.icon, size: 72 * s, color: ink),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 40 * s,
                          color: ink,
                        ),
                      ],
                    ),
                    SizedBox(height: 16 * s),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        info.title,
                        style: appText(44 * s, weight: 800, color: ink),
                      ),
                    ),
                    SizedBox(height: 4 * s),
                    Text(
                      info.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: appText(
                        22 * s,
                        weight: 500,
                        color: ink,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
