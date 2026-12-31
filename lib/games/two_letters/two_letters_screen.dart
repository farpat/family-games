import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../ears.dart';
import '../../sounds.dart';
import '../../theme.dart';
import '../../words/groq_theme_judge.dart';
import '../../widgets/block.dart';
import '../../widgets/game_card.dart';
import '../../widgets/menu_button.dart';
import '../../widgets/buzzer_panel.dart';
import '../team.dart';
import 'draw_timeline.dart';
import 'two_letters_game.dart';

typedef _Draw = ({String theme, String first, String second});

class TwoLettersScreen extends StatefulWidget {
  const TwoLettersScreen({super.key, this.game});

  /// Injected by tests; the screen makes its own game otherwise.
  final TwoLettersGame? game;

  @override
  State<TwoLettersScreen> createState() => _TwoLettersScreenState();
}

class _TwoLettersScreenState extends State<TwoLettersScreen>
    with TickerProviderStateMixin {
  late final TwoLettersGame _game =
      widget.game ??
      TwoLettersGame(listen: Ears.listen, judgeTheme: GroqThemeJudge.judge);

  /// Plays the draw of each round: the theme, then each letter.
  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: drawMs),
  );
  late int _drawnRound = _game.round;

  /// The draw on screen, and the one before: the reels start from it.
  _Draw _shown = (theme: '', first: '', second: '');
  _Draw _previous = (theme: '', first: '', second: '');

  /// Reels already locked in this draw.
  int _lockedReels = 0;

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
      // The hand stays until the players judge: the word may be right.
      if (status == AnimationStatus.completed) Sound.gong.play();
    });
    _draw.addListener(_onDrawTick);
    Ears.prepare();
    _playDraw();
  }

  void _playDraw() {
    _previous = _shown;
    _shown = (
      theme: _game.theme,
      first: _game.firstLetter,
      second: _game.secondLetter,
    );
    _lockedReels = 0;
    Sound.draw.play();
    _draw.forward(from: 0);
  }

  /// The phone taps in the hand each time a reel locks.
  void _onDrawTick() {
    final ms = _draw.value * drawMs;
    final locked = [
      themeReel,
      firstLetterReel,
      secondLetterReel,
    ].where((reel) => reel.isLocked(ms)).length;
    if (locked > _lockedReels) HapticFeedback.mediumImpact();
    _lockedReels = locked;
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
        (buzzed == Team.blue ? Sound.buzzBlue : Sound.buzzRed).play();
        _countdown.forward(from: 0);
      }
    }
    // The team said its word in time: no gong over it.
    if (_game.heard != null) _countdown.stop();
  }

  @override
  void dispose() {
    Ears.stop();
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
                child: GameTable(
                  color: _game.buzzedTeam?.band ?? AppColors.felt,
                  child: _Board(
                    game: _game,
                    from: _previous,
                    ms: _draw.value * drawMs,
                    scale: s,
                  ),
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

class _Board extends StatelessWidget {
  const _Board({
    required this.game,
    required this.from,
    required this.ms,
    required this.scale,
  });

  final TwoLettersGame game;

  /// What the reels show before they turn.
  final _Draw from;

  /// Time since the start of the draw.
  final double ms;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final drawing = ms < drawMs;
    final letterPool = letters.split('');
    return SafeArea(
      left: false,
      right: false,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40 * s, vertical: 24 * s),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: MenuButton(scale: s, asksToLeave: game.hasScore),
                  ),
                ),
                Text(
                  'Thème',
                  style: appText(24 * s, weight: 600, color: AppColors.muted),
                ),
                Expanded(
                  child: Text(
                    'Manche ${game.round}',
                    textAlign: TextAlign.end,
                    style: appText(24 * s, weight: 600, color: AppColors.muted),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 96 * s,
              child: _ReelWindow(
                reel: themeReel,
                ms: ms,
                cellHeight: 96 * s,
                pool: themes,
                from: from.theme,
                value: game.theme,
                style: appText(
                  72 * s,
                  weight: 800,
                  height: 1.05,
                  color: themeReel.isLocked(ms)
                      ? AppColors.text
                      : AppColors.faint,
                ),
              ),
            ),
            SizedBox(height: 12 * s),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LetterTile(
                  reel: firstLetterReel,
                  ms: ms,
                  pool: letterPool,
                  from: from.first,
                  value: game.firstLetter,
                  lit: game.isHeard(game.firstLetter),
                  scale: s,
                ),
                SizedBox(width: 32 * s),
                _LetterTile(
                  reel: secondLetterReel,
                  ms: ms,
                  pool: letterPool,
                  from: from.second,
                  value: game.secondLetter,
                  lit: game.isHeard(game.secondLetter),
                  scale: s,
                ),
              ],
            ),
            SizedBox(height: 12 * s),
            Expanded(
              child: Center(
                // Shrinks on short screens instead of overflowing.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: drawing
                      ? const SizedBox.shrink()
                      : game.buzzedTeam == null
                      ? _Waiting(game: game, scale: s)
                      : _Verdict(game: game, scale: s),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A window on a reel: the cells go down behind it and stop on [value].
class _ReelWindow extends StatelessWidget {
  const _ReelWindow({
    required this.reel,
    required this.ms,
    required this.cellHeight,
    required this.pool,
    required this.from,
    required this.value,
    required this.style,
  });

  final Reel reel;
  final double ms;
  final double cellHeight;
  final List<String> pool;
  final String from;
  final String value;
  final TextStyle style;

  String _cell(int index) {
    if (index == 0) return from;
    return pool[(pool.indexOf(value) + index - reel.steps) % pool.length];
  }

  @override
  Widget build(BuildContext context) {
    final position = reel.positionAt(ms);
    final base = position.floor();
    // Once still, only the value is in the tree.
    final cells = position == base ? [base] : [base, base + 1];
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final index in cells)
            Transform.translate(
              offset: Offset(0, (position - index) * cellHeight),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(_cell(index), maxLines: 1, style: style),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A thick letter tile. The letters turn inside; when the reel locks, the
/// tile sinks under the hit, lights up, then comes back.
class _LetterTile extends StatelessWidget {
  const _LetterTile({
    required this.reel,
    required this.ms,
    required this.pool,
    required this.from,
    required this.value,
    required this.lit,
    required this.scale,
  });

  final Reel reel;
  final double ms;
  final List<String> pool;
  final String from;
  final String value;

  /// True when the heard word has the letter.
  final bool lit;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final impact = reel.impactAt(ms);
    final turning = !reel.isLocked(ms);
    final shade = AppColors.ink.withValues(alpha: turning ? 0.45 : 0);
    return Block(
      scale: s,
      thickness: 12,
      radius: 36,
      pressed: impact,
      color: Color.lerp(AppColors.text, AppColors.peach, lit ? 1 : impact)!,
      child: Container(
        width: 200 * s,
        height: 188 * s,
        // Dark at the top and the bottom: the reel looks round.
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(36 * s),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              shade,
              shade.withValues(alpha: 0),
              shade.withValues(alpha: 0),
              shade,
            ],
            stops: const [0, 0.35, 0.65, 1],
          ),
        ),
        child: _ReelWindow(
          reel: reel,
          ms: ms,
          cellHeight: 188 * s,
          pool: pool,
          from: from,
          value: value,
          style: appText(150 * s, weight: 800, color: AppColors.ink, height: 1),
        ),
      ),
    );
  }
}

/// After a buzz: the players say if the word is right.
class _Verdict extends StatelessWidget {
  const _Verdict({required this.game, required this.scale});

  final TwoLettersGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final heard = game.heard;
    // The table takes the team colour: no need to say who buzzed.
    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (game.unheard) ...[
          BlockButton(
            label: 'Répéter',
            icon: Icons.mic_rounded,
            color: AppColors.peach,
            fontSize: 40,
            verticalPadding: 24,
            scale: s,
            onPressed: game.repeat,
          ),
          SizedBox(width: 40 * s),
        ],
        BlockButton(
          label: 'Raté',
          icon: Icons.close_rounded,
          fontSize: 40,
          verticalPadding: 24,
          scale: s,
          onPressed: () {
            Sound.wrong.play();
            game.reject();
          },
        ),
        SizedBox(width: 40 * s),
        BlockButton(
          label: 'Trouvé, +1',
          icon: Icons.check_rounded,
          color: AppColors.paper,
          fontSize: 40,
          verticalPadding: 24,
          scale: s,
          onPressed: () {
            Sound.found.play();
            game.accept();
          },
        ),
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (game.listening)
          Icon(
            Icons.mic_rounded,
            size: 56 * s,
            color: AppColors.text,
            semanticLabel: 'Le téléphone écoute',
          )
        else if (game.unheard)
          Semantics(
            liveRegion: true,
            child: Text('Pas entendu', style: appText(40 * s, weight: 800)),
          )
        else if (heard != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('« $heard »', style: appText(48 * s, weight: 800)),
              SizedBox(width: 16 * s),
              // Nothing when the phone does not know: the players judge.
              SizedBox.square(
                dimension: 48 * s,
                child: switch (game.isRight) {
                  null => null,
                  true => _Badge(
                    icon: Icons.check_rounded,
                    label: 'Mot juste',
                    color: AppColors.ink,
                    scale: s,
                  ),
                  false => _Badge(
                    icon: Icons.close_rounded,
                    label: 'Mot faux',
                    color: AppColors.alert,
                    scale: s,
                  ),
                },
              ),
            ],
          ),
        SizedBox(height: 20 * s),
        buttons,
      ],
    );
  }
}

/// What the phone thinks of the word. On a paper disc: red cannot be seen on
/// the colors of the teams.
class _Badge extends StatelessWidget {
  const _Badge({
    required this.icon,
    required this.label,
    required this.color,
    required this.scale,
  });

  final IconData icon;
  final String label;
  final Color color;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.paper,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 40 * scale, color: color, semanticLabel: label),
      ),
    );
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
        SizedBox(height: 16 * scale),
        BlockButton(
          label: 'Nouveau tirage',
          color: AppColors.peach,
          fontSize: 30,
          scale: scale,
          onPressed: game.skip,
        ),
      ],
    );
  }
}
