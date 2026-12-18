import 'package:material_ui/material_ui.dart';

import '../../sounds.dart';
import '../../theme.dart';
import '../../widgets/game_card.dart';
import '../../widgets/menu_button.dart';
import '../../widgets/paper_card.dart';
import '../../widgets/block.dart';
import '../../widgets/team_score.dart';
import '../../words/word_kind.dart';
import '../../words/word_stock.dart';
import '../game_info.dart';
import '../team.dart';
import 'hangman_game.dart';

/// The team calls letters out loud; the player with the phone taps them.
class HangmanScreen extends StatefulWidget {
  const HangmanScreen({super.key, this.game});

  /// Injected by tests; the screen makes its own game otherwise.
  final HangmanGame? game;

  @override
  State<HangmanScreen> createState() => _HangmanScreenState();
}

class _HangmanScreenState extends State<HangmanScreen> {
  late final HangmanGame _game =
      widget.game ??
      HangmanGame(freshWord: () => WordStock.shared.take(WordKind.hangman));
  late int _shownCalls = _game.called.length;
  late HangmanPhase _shownPhase = _game.phase;

  @override
  void initState() {
    super.initState();
    _game.addListener(_onGameChanged);
  }

  void _onGameChanged() {
    final calls = _game.called.length;
    final newCall = calls > _shownCalls;
    _shownCalls = calls;
    if (_game.phase != _shownPhase) {
      _shownPhase = _game.phase;
      switch (_shownPhase) {
        case HangmanPhase.won:
          Sound.found.play();
        case HangmanPhase.lost:
          Sound.gong.play();
        case HangmanPhase.playing:
          break;
      }
    } else if (newCall) {
      final last = _game.called.last;
      (_game.isInWord(last) ? Sound.tile : Sound.wrong).play();
    }
  }

  @override
  void dispose() {
    _game.removeListener(_onGameChanged);
    if (widget.game == null) _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = scaleOf(context, designHeight: 600);
    final insets = MediaQuery.paddingOf(context);
    final edge = insets.left > insets.right ? insets.left : insets.right;
    return Scaffold(
      body: ListenableBuilder(
        listenable: _game,
        builder: (context, _) {
          final game = _game;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 280 * s + edge,
                color: game.team.band,
                padding: EdgeInsets.fromLTRB(
                  edge + 28 * s,
                  insets.top + 28 * s,
                  28 * s,
                  insets.bottom + 28 * s,
                ),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: MenuButton(scale: s, hasScore: game.hasScore),
                    ),
                    SizedBox(height: 12 * s),
                    Text(game.team.name, style: appText(28 * s)),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 16 * s),
                        // The man is drawn on a sheet of paper.
                        child: PaperCard(
                          scale: s,
                          radius: 18,
                          padding: EdgeInsets.all(18 * s),
                          child: CustomPaint(
                            painter: _Gallows(
                              strokes: game.errors,
                              hanged: game.phase == HangmanPhase.lost,
                              width: 8 * s,
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _errorsLeft(game),
                        style: appText(24 * s, weight: 600),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GameTable(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      32 * s,
                      insets.top + 24 * s,
                      edge + 32 * s,
                      insets.bottom + 24 * s,
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Keeps its place: the word does not jump.
                            Visibility(
                              visible: game.canUndo,
                              maintainSize: true,
                              maintainAnimation: true,
                              maintainState: true,
                              child: BlockButton(
                                label: 'Annuler',
                                icon: Icons.undo_rounded,
                                fontSize: 22,
                                verticalPadding: 6,
                                scale: s,
                                onPressed: game.undo,
                              ),
                            ),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: _Scores(game: game, scale: s),
                              ),
                            ),
                          ],
                        ),
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                children: [
                                  if (game.theme.isNotEmpty) ...[
                                    Text(
                                      'Thème : ${game.theme}',
                                      style: appText(
                                        34 * s,
                                        weight: 700,
                                        color: hangmanInfo.color,
                                      ),
                                    ),
                                    SizedBox(height: 16 * s),
                                  ],
                                  _Word(game: game, scale: s),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 280 * s,
                          child: game.phase == HangmanPhase.playing
                              ? _Keyboard(game: game, scale: s)
                              : _End(game: game, scale: s),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _errorsLeft(HangmanGame game) {
    final left = HangmanGame.maxErrors - game.errors;
    return switch (game.phase) {
      HangmanPhase.lost => 'Pendu !',
      HangmanPhase.won => '',
      _ when left == 1 => 'Dernière erreur possible',
      _ => '$left erreurs possibles',
    };
  }
}

class _Scores extends StatelessWidget {
  const _Scores({required this.game, required this.scale});

  final HangmanGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final team in Team.values)
          Padding(
            padding: EdgeInsets.only(left: 28 * s),
            // On one line: the word needs the height.
            child: TeamScore(
              team: team,
              score: game.scoreOf(team),
              scale: s,
              inLine: true,
              onAdd: () => game.addPoint(team),
              onRemove: () => game.removePoint(team),
            ),
          ),
      ],
    );
  }
}

/// The word: a letter tile for each found letter, an empty place for each
/// letter still to find.
class _Word extends StatelessWidget {
  const _Word({required this.game, required this.scale});

  final HangmanGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, char) in game.shown.indexed)
          if (char == ' ')
            SizedBox(width: 36 * s)
          else
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4 * s),
              child: _tile(game.word[index], char, s),
            ),
      ],
    );
  }

  Widget _tile(String letter, String? shown, double s) {
    final base = baseLetter(letter);
    // A hyphen or an apostrophe is no tile.
    if (base == null) return Text(letter, style: appText(72 * s, weight: 800));
    if (shown == null) {
      return Padding(
        padding: EdgeInsets.only(bottom: 8 * s),
        child: Container(
          width: 72 * s,
          height: 88 * s,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(14 * s),
            border: Border.all(color: AppColors.muted, width: 2.5 * s),
          ),
        ),
      );
    }
    // Letters the team did not find, shown at the end.
    final missed =
        game.phase == HangmanPhase.lost && !game.called.contains(base);
    return Block(
      scale: s,
      thickness: 8,
      radius: 14,
      color: missed ? const Color(0xFFF2B3B6) : AppColors.paper,
      child: SizedBox(
        width: 72 * s,
        height: 88 * s,
        child: Center(
          child: Text(
            shown,
            style: appText(
              62 * s,
              weight: 800,
              height: 1.1,
              color: AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// AZERTY, as on the phones of the players.
class _Keyboard extends StatelessWidget {
  const _Keyboard({required this.game, required this.scale});

  static const _rows = ['AZERTYUIOP', 'QSDFGHJKLM', 'WXCVBN'];

  final HangmanGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return LayoutBuilder(
      builder: (context, box) {
        final gap = 8 * s;
        final key = (box.maxWidth - 9 * gap) / 10;
        final height = ((box.maxHeight - 3 * gap) / 3).clamp(0.0, key);
        return Column(
          children: [
            for (final row in _rows) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final (index, letter) in row.split('').indexed) ...[
                    if (index > 0) SizedBox(width: gap),
                    SizedBox(
                      width: key,
                      height: height,
                      child: _Key(letter: letter, game: game, scale: s),
                    ),
                  ],
                  if (row.length < 10) ...[
                    SizedBox(width: gap * 2),
                    SizedBox(
                      height: height,
                      width: key * 3,
                      child: BlockButton(
                        label: 'Mot trouvé',
                        color: hangmanInfo.color,
                        verticalPadding: 4,
                        scale: s,
                        onPressed: game.sayWord,
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: gap),
            ],
          ],
        );
      },
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.letter, required this.game, required this.scale});

  final String letter;
  final HangmanGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final called = game.called.contains(letter);
    final right = called && game.isInWord(letter);
    return Semantics(
      button: true,
      enabled: !called,
      label: letter,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: called ? null : () => game.call(letter),
        // A called letter is pushed down for good.
        child: Block(
          scale: s,
          thickness: 7,
          radius: 14,
          pressed: called ? 1 : 0,
          color: switch ((called, right)) {
            (false, _) => AppColors.paper,
            (true, true) => const Color(0xFFB8D8C2),
            (true, false) => AppColors.feltShade,
          },
          edgeColor: called ? Colors.transparent : AppColors.tileEdge,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                letter,
                style:
                    appText(
                      36 * s,
                      weight: 800,
                      color: called && !right ? AppColors.faint : AppColors.ink,
                    ).copyWith(
                      decoration: called && !right
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: AppColors.faint,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _End extends StatelessWidget {
  const _End({required this.game, required this.scale});

  final HangmanGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final next = game.team.other;
    final won = game.phase == HangmanPhase.won;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            Text(
              won
                  ? '+1 pour l\'${game.team.name.toLowerCase()}'
                  : 'Pendu, aucun point',
              style: appText(56 * s, weight: 800),
            ),
            SizedBox(height: 28 * s),
            BlockButton(
              label: 'Au tour de l\'${next.name.toLowerCase()}',
              icon: Icons.arrow_forward_rounded,
              color: AppColors.paper,
              fontSize: 30,
              scale: s,
              onPressed: game.nextWord,
            ),
          ],
        ),
      ),
    );
  }
}

/// The gallows and the man, one stroke for each wrong letter.
class _Gallows extends CustomPainter {
  _Gallows({required this.strokes, required this.hanged, required this.width});

  final int strokes;
  final bool hanged;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final origin = Offset((size.width - side) / 2, (size.height - side) / 2);
    Offset at(double x, double y) => origin + Offset(x * side, y * side);
    final paint = Paint()
      ..color = hanged ? AppColors.alert : AppColors.ink
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final steps = <void Function()>[
      () => canvas.drawLine(at(0.08, 0.96), at(0.72, 0.96), paint),
      () => canvas.drawLine(at(0.24, 0.96), at(0.24, 0.04), paint),
      () => canvas.drawLine(at(0.24, 0.04), at(0.72, 0.04), paint),
      () => canvas.drawLine(at(0.72, 0.04), at(0.72, 0.2), paint),
      () => canvas.drawCircle(at(0.72, 0.29), 0.09 * side, paint),
      () => canvas.drawLine(at(0.72, 0.38), at(0.72, 0.66), paint),
      () {
        canvas.drawLine(at(0.72, 0.45), at(0.59, 0.57), paint);
        canvas.drawLine(at(0.72, 0.45), at(0.85, 0.57), paint);
      },
      () {
        canvas.drawLine(at(0.72, 0.66), at(0.61, 0.84), paint);
        canvas.drawLine(at(0.72, 0.66), at(0.83, 0.84), paint);
      },
    ];
    for (final step in steps.take(strokes)) {
      step();
    }
  }

  @override
  bool shouldRepaint(_Gallows old) =>
      old.strokes != strokes || old.hanged != hanged || old.width != width;
}
