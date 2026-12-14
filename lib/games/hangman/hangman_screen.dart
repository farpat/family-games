import 'package:material_ui/material_ui.dart';

import '../../sounds.dart';
import '../../theme.dart';
import '../../widgets/menu_button.dart';
import '../../widgets/pill_button.dart';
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
  late final HangmanGame _game = widget.game ?? HangmanGame();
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
      (_game.isInWord(last) ? Sound.tick : Sound.buzz).play();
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
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    32 * s,
                    insets.top + 24 * s,
                    edge + 32 * s,
                    insets.bottom + 24 * s,
                  ),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: _Scores(game: game, scale: s),
                      ),
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _Word(game: game, scale: s),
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
    return Text.rich(
      TextSpan(
        children: [
          for (final team in Team.values) ...[
            if (team != Team.values.first)
              TextSpan(
                text: '   ',
                style: appText(28 * s, color: AppColors.faint),
              ),
            TextSpan(
              text: '${team.name.split(' ').last} ',
              style: appText(26 * s, weight: 600, color: team.buzzer),
            ),
            TextSpan(
              text: '${game.scoreOf(team)}',
              style: appText(32 * s, weight: 800, color: team.buzzer),
            ),
          ],
        ],
      ),
    );
  }
}

/// The word: found letters, a line under each letter still to find.
class _Word extends StatelessWidget {
  const _Word({required this.game, required this.scale});

  final HangmanGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final missed = game.phase == HangmanPhase.lost;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (index, char) in game.shown.indexed)
          if (char == ' ')
            SizedBox(width: 40 * s)
          else
            Container(
              width: 62 * s,
              margin: EdgeInsets.symmetric(horizontal: 5 * s),
              padding: EdgeInsets.only(bottom: 4 * s),
              decoration: baseLetter(game.word[index]) == null
                  ? null
                  : BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: AppColors.muted,
                          width: 5 * s,
                        ),
                      ),
                    ),
              alignment: Alignment.center,
              child: Text(
                char ?? ' ',
                style: appText(
                  72 * s,
                  weight: 800,
                  height: 1.1,
                  // Letters the team did not find, shown at the end.
                  color:
                      missed &&
                          !game.called.contains(baseLetter(game.word[index]))
                      ? const Color(0xFFE89A9F)
                      : AppColors.text,
                ),
              ),
            ),
      ],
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
        final height = ((box.maxHeight - 3 * gap - 64 * s) / 3).clamp(0.0, key);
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
                      child: _SayWord(game: game, scale: s),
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
    final (background, foreground) = switch ((called, right)) {
      (false, _) => (AppColors.text, AppColors.ink),
      (true, true) => (const Color(0xFF5E8F6E), AppColors.text),
      (true, false) => (AppColors.surface, AppColors.faint),
    };
    return Semantics(
      button: true,
      label: letter,
      excludeSemantics: true,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(14 * s),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: called ? null : () => game.call(letter),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                letter,
                style: appText(34 * s, weight: 800, color: foreground).copyWith(
                  decoration: called && !right
                      ? TextDecoration.lineThrough
                      : null,
                  decorationColor: foreground,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The team said the whole word out loud.
class _SayWord extends StatelessWidget {
  const _SayWord({required this.game, required this.scale});

  final HangmanGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14 * s),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: game.sayWord,
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 8 * s),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('Mot dit, +1', style: appText(26 * s, weight: 700)),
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
    final next = game.team == Team.blue ? Team.red : Team.blue;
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
            PillButton(
              label: 'Au tour de l\'${next.name.toLowerCase()}',
              icon: Icons.arrow_forward_rounded,
              light: true,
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
      ..color = hanged ? const Color(0xFFE89A9F) : AppColors.text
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
