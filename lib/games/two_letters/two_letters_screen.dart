import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../sounds.dart';
import '../../theme.dart';
import '../../widgets/menu_button.dart';
import '../../widgets/pill_button.dart';
import '../../widgets/buzzer_panel.dart';
import '../team.dart';
import 'two_letters_game.dart';

class TwoLettersScreen extends StatefulWidget {
  const TwoLettersScreen({super.key, this.game});

  /// Injected by tests; the screen makes its own game otherwise.
  final TwoLettersGame? game;

  @override
  State<TwoLettersScreen> createState() => _TwoLettersScreenState();
}

class _TwoLettersScreenState extends State<TwoLettersScreen>
    with TickerProviderStateMixin {
  late final TwoLettersGame _game = widget.game ?? TwoLettersGame();

  /// Plays the draw of each round: the theme, then each letter.
  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  late int _drawnRound = _game.round;

  /// Time left to the team that buzzed to say its word.
  late final AnimationController _countdown = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );
  Team? _countingTeam;

  @override
  void initState() {
    super.initState();
    _game.addListener(_onGameChanged);
    _countdown.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        Sound.gong.play();
        _game.release();
      }
    });
    _playDraw();
  }

  void _playDraw() {
    Sound.drumroll.play();
    _draw.forward(from: 0);
  }

  void _onGameChanged() {
    if (_game.round != _drawnRound) {
      _drawnRound = _game.round;
      _playDraw();
    }
    final buzzed = _game.buzzedTeam;
    if (buzzed != _countingTeam) {
      _countingTeam = buzzed;
      if (buzzed == null) {
        _countdown.stop();
      } else {
        Sound.buzz.play();
        _countdown.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _game.removeListener(_onGameChanged);
    _draw.dispose();
    _countdown.dispose();
    if (widget.game == null) _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The game screen is less tall than the menu, so phones get bigger
    // buzzers.
    final s = scaleOf(context, designHeight: 600);
    // Both bands get the same edge margin, even when only one side has a
    // camera cutout or a navigation bar.
    final insets = MediaQuery.paddingOf(context);
    final edge = max(insets.left, insets.right);
    return Scaffold(
      body: ListenableBuilder(
        listenable: Listenable.merge([_game, _draw, _countdown]),
        builder: (context, _) {
          final drawing = _draw.isAnimating;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TeamPanel(
                team: Team.blue,
                game: _game,
                scale: s,
                edge: edge,
                drawing: drawing,
                countdown: _countdown.value,
              ),
              Expanded(
                // The board takes the color of the team that buzzed, so
                // everyone sees at once who has the hand.
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  color: _game.buzzedTeam?.band ?? AppColors.background,
                  child: _Board(game: _game, draw: _draw.value, scale: s),
                ),
              ),
              _TeamPanel(
                team: Team.red,
                game: _game,
                scale: s,
                edge: edge,
                drawing: drawing,
                countdown: _countdown.value,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TeamPanel extends StatelessWidget {
  const _TeamPanel({
    required this.team,
    required this.game,
    required this.scale,
    required this.edge,
    required this.drawing,
    required this.countdown,
  });

  final Team team;
  final TwoLettersGame game;

  /// Progress of the answer time after a buzz, from 0 to 1.
  final double countdown;
  final double scale;
  final double edge;

  /// Buzzers wait until the letters are drawn.
  final bool drawing;

  @override
  Widget build(BuildContext context) {
    return BuzzerPanel(
      team: team,
      score: game.scoreOf(team),
      onAdd: () => game.addPoint(team),
      onRemove: () => game.removePoint(team),
      onBuzz: () {
        if (!drawing) game.buzz(team);
      },
      scale: scale,
      edge: edge,
      otherTeamBuzzed: game.buzzedTeam != null && game.buzzedTeam != team,
      waiting: drawing,
      countdown: game.buzzedTeam == team ? countdown : null,
    );
  }
}

/// Shows [value] once [t] reaches [settleAt], and cycles through [pool]
/// before, slower and slower like a slot machine.
String _slot(List<String> pool, String value, double t, double settleAt) {
  if (t >= settleAt) return value;
  final progress = t / settleAt;
  // Ease out: many changes at first, fewer near the end.
  final ticks = (1 - pow(1 - progress, 2)) * 22;
  return pool[(ticks.floor() + value.hashCode) % pool.length];
}

/// Small bounce when a slot stops.
double _pop(double t, double settleAt) {
  const length = 0.08;
  if (t < settleAt || t > settleAt + length) return 1;
  return 1 + 0.12 * sin((t - settleAt) / length * pi);
}

class _Board extends StatelessWidget {
  const _Board({required this.game, required this.draw, required this.scale});

  final TwoLettersGame game;

  /// Progress of the round draw, from 0 to 1.
  final double draw;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final buzzedTeam = game.buzzedTeam;
    final drawing = draw < 1;
    const themeAt = 0.4, firstAt = 0.65, secondAt = 0.88;
    final letterPool = letters.split('');
    final theme = _slot(themes, game.theme, draw, themeAt);
    final first = _slot(letterPool, game.firstLetter, draw, firstAt);
    final second = _slot(letterPool, game.secondLetter, draw, secondAt);
    return SafeArea(
      left: false,
      right: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40 * s, vertical: 32 * s),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MenuButton(scale: s, hasScore: game.hasScore),
                Text(
                  'Manche ${game.round}',
                  style: appText(22 * s, weight: 500, color: AppColors.muted),
                ),
              ],
            ),
            SizedBox(height: 28 * s),
            Text(
              'THÈME',
              style: appText(
                22 * s,
                color: AppColors.muted,
                letterSpacing: 3 * s,
              ),
            ),
            SizedBox(height: 6 * s),
            Transform.scale(
              scale: _pop(draw, themeAt),
              child: Opacity(
                opacity: draw < themeAt ? 0.5 : 1,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    theme,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: appText(72 * s, weight: 800, height: 1.05),
                  ),
                ),
              ),
            ),
            SizedBox(height: 28 * s),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LetterTile(
                  first,
                  scale: s,
                  pop: _pop(draw, firstAt),
                  settled: draw >= firstAt,
                ),
                SizedBox(width: 32 * s),
                _LetterTile(
                  second,
                  scale: s,
                  pop: _pop(draw, secondAt),
                  settled: draw >= secondAt,
                ),
              ],
            ),
            Expanded(
              child: Center(
                // Shrinks on short screens instead of overflowing.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: drawing
                      ? Text(
                          'Tirage en cours…',
                          style: appText(28 * s, color: AppColors.muted),
                        )
                      : buzzedTeam == null
                      ? _Waiting(game: game, scale: s)
                      : Text(
                          buzzedTeam.buzzedText,
                          style: appText(44 * s, weight: 800),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  const _LetterTile(
    this.letter, {
    required this.scale,
    required this.pop,
    required this.settled,
  });

  final String letter;
  final double scale;
  final double pop;

  /// False while the letter still spins: the tile stays dimmed.
  final bool settled;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      width: 200 * scale,
      height: 200 * scale,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: settled ? AppColors.text : AppColors.muted,
        borderRadius: BorderRadius.circular(36 * scale),
      ),
      child: Text(
        letter,
        style: appText(
          150 * scale,
          weight: 800,
          color: AppColors.ink,
          height: 1,
        ),
      ),
    );
    return Transform.scale(scale: pop, child: tile);
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.game, required this.scale});

  final TwoLettersGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Un mot du thème qui contient les deux lettres',
          textAlign: TextAlign.center,
          style: appText(26 * scale, weight: 500, color: AppColors.muted),
        ),
        SizedBox(height: 20 * scale),
        PillButton(
          label: 'Passer, nouveau tirage',
          scale: scale,
          onPressed: game.skip,
        ),
      ],
    );
  }
}
