import 'package:material_ui/material_ui.dart';

import '../../secure_screen.dart';
import '../../sounds.dart';
import '../../theme.dart';
import '../../tv/tv_link.dart';
import '../../widgets/menu_button.dart';
import '../../widgets/pill_button.dart';
import '../../widgets/team_score.dart';
import '../game_info.dart';
import '../team.dart';
import 'turn_game.dart';
import 'word_banks.dart';

/// Builds the play area of a turn: the theme for mimes, a canvas for
/// drawing.
typedef PlayAreaBuilder =
    Widget Function(BuildContext context, TurnGame game, double scale);

/// Shared screen of the turn games. One player reads a secret word that the
/// TV does not show, then mimes or draws it for the team.
class TurnGameScreen extends StatefulWidget {
  const TurnGameScreen({
    super.key,
    required this.info,
    required this.bank,
    required this.turnSeconds,
    required this.playArea,
    this.secretDetail,
    this.clockInBand = false,
    this.chainWords = false,
    this.showWord = false,
    this.game,
  });

  /// A turn goes on until the time is over, word after word.
  final bool chainWords;

  /// The player reads the word all along the turn (Tabou): the phone stays
  /// hidden from the TV, which gets the clock when it is a second screen.
  final bool showWord;

  /// Keeps the clock in the side band, when the play area needs all its
  /// room (a drawing). Otherwise the clock sits big above the play area.
  final bool clockInBand;

  /// More for the player only, under the secret word (forbidden words).
  final PlayAreaBuilder? secretDetail;

  /// Name, icon and colour of the game, as on its menu card.
  final GameInfo info;
  final WordBank bank;

  /// Time of a turn until the players choose another one.
  final int turnSeconds;
  final PlayAreaBuilder playArea;

  /// Injected by tests; the screen makes its own game otherwise.
  final TurnGame? game;

  @override
  State<TurnGameScreen> createState() => _TurnGameScreenState();
}

class _TurnGameScreenState extends State<TurnGameScreen>
    with SingleTickerProviderStateMixin {
  late final TurnGame _game =
      widget.game ??
      TurnGame(
        bank: widget.bank,
        turnSeconds: widget.turnSeconds,
        chainWords: widget.chainWords,
      );
  late final AnimationController _clock = AnimationController(vsync: this);
  TurnPhase _shownPhase = TurnPhase.ready;

  @override
  void initState() {
    super.initState();
    _game.addListener(_onGameChanged);
    _clock.addStatusListener((status) {
      if (status == AnimationStatus.completed) _game.timeUp();
    });
    _clock.addListener(_tickLastSeconds);
  }

  int _secondsLeft = 0;

  /// A tick on each of the last 5 seconds.
  void _tickLastSeconds() {
    final left = (_game.turnSeconds * (1 - _clock.value)).ceil();
    if (left == _secondsLeft) return;
    _secondsLeft = left;
    if (left >= 1 && left <= 5) Sound.tick.play();
    _sendToTv();
  }

  /// The TV board follows the turn while the word is on the phone.
  void _sendToTv() {
    if (!widget.showWord) return;
    final phase = _game.phase;
    if (phase != TurnPhase.secret && phase != TurnPhase.playing) {
      TvLink.hide();
      return;
    }
    TvLink.show((
      team: _game.team.name,
      teamColor: _game.team.band.toARGB32(),
      theme: _game.theme,
      secondsLeft: _secondsLeft,
      seconds: _game.turnSeconds,
      // One word a turn: no count to show.
      found: widget.chainWords ? _game.foundThisTurn : -1,
      playing: phase == TurnPhase.playing,
    ));
  }

  int _shownFound = 0;

  void _onGameChanged() {
    final foundOne = _game.foundThisTurn > _shownFound;
    _shownFound = _game.foundThisTurn;
    if (_game.phase == _shownPhase) {
      // A found word in a chained turn, which goes on.
      if (foundOne) Sound.found.play();
      _sendToTv();
      return;
    }
    _shownPhase = _game.phase;
    if (_shownPhase == TurnPhase.secret ||
        (_shownPhase == TurnPhase.playing && widget.showWord)) {
      SecureScreen.enable();
    } else {
      SecureScreen.disable();
    }
    if (_shownPhase == TurnPhase.playing) {
      _secondsLeft = _game.turnSeconds;
      _clock.duration = Duration(seconds: _game.turnSeconds);
      _clock.forward(from: 0);
      Sound.start.play();
    } else {
      _clock.stop();
    }
    if (_shownPhase == TurnPhase.result) {
      (_game.found ? Sound.found : Sound.gong).play();
    }
    _sendToTv();
  }

  @override
  void dispose() {
    SecureScreen.disable();
    if (widget.showWord) TvLink.hide();
    _game.removeListener(_onGameChanged);
    _clock.dispose();
    if (widget.game == null) _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = scaleOf(context, designHeight: 600);
    return Scaffold(
      body: ListenableBuilder(
        listenable: _game,
        builder: (context, _) => switch (_game.phase) {
          TurnPhase.ready => _Ready(widget: widget, game: _game, scale: s),
          TurnPhase.secret => _Secret(widget: widget, game: _game, scale: s),
          TurnPhase.playing => _Playing(
            widget: widget,
            game: _game,
            clock: _clock,
            scale: s,
          ),
          TurnPhase.result => _Result(game: _game, scale: s),
        },
      ),
    );
  }
}

/// Padding of a full screen page, clear of the camera and system bars.
EdgeInsets _pagePadding(BuildContext context, double s) {
  final insets = MediaQuery.paddingOf(context);
  final side = insets.left > insets.right ? insets.left : insets.right;
  return EdgeInsets.fromLTRB(
    side + 48 * s,
    insets.top + 32 * s,
    side + 48 * s,
    insets.bottom + 32 * s,
  );
}

/// The menu button at the top left, the content centred below.
class _WithMenu extends StatelessWidget {
  const _WithMenu({
    required this.game,
    required this.scale,
    required this.child,
  });

  final TurnGame game;
  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: MenuButton(scale: scale, hasScore: game.hasScore),
        ),
        Expanded(child: Center(child: child)),
      ],
    );
  }
}

/// The icon and the name of the game, small, to know what is played.
class _GameTitle extends StatelessWidget {
  const _GameTitle({required this.info, required this.scale});

  final GameInfo info;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(info.icon, size: 34 * s, color: info.color),
        SizedBox(width: 12 * s),
        Text(
          info.title,
          style: appText(28 * s, weight: 700, color: info.color),
        ),
      ],
    );
  }
}

/// What to do with the word, in the colour of the game: « Mime ce mot ».
class _Task extends StatelessWidget {
  const _Task({required this.info, required this.scale});

  final GameInfo info;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(info.icon, size: 40 * s, color: info.color),
        SizedBox(width: 12 * s),
        Text(info.task, style: appText(36 * s, weight: 800, color: info.color)),
      ],
    );
  }
}

class _Scores extends StatelessWidget {
  const _Scores({required this.game, required this.scale});

  final TurnGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final team in Team.values) ...[
          if (team != Team.values.first) SizedBox(width: 64 * scale),
          TeamScore(
            team: team,
            score: game.scoreOf(team),
            onAdd: () => game.addPoint(team),
            onRemove: () => game.removePoint(team),
            scale: scale,
          ),
        ],
      ],
    );
  }
}

class _Ready extends StatelessWidget {
  const _Ready({required this.widget, required this.game, required this.scale});

  final TurnGameScreen widget;
  final TurnGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Container(
      color: game.team.band,
      padding: _pagePadding(context, s),
      child: Column(
        children: [
          Row(
            children: [
              MenuButton(scale: s, hasScore: game.hasScore),
              const Spacer(),
              _GameTitle(info: widget.info, scale: s),
            ],
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Au tour de',
                          style: appText(32 * s, color: AppColors.muted),
                        ),
                        Text(
                          game.team.name,
                          style: appText(84 * s, weight: 800, height: 1.05),
                        ),
                        SizedBox(height: 8 * s),
                        Text(
                          widget.info.description,
                          style: appText(
                            32 * s,
                            weight: 600,
                            color: widget.info.color,
                          ),
                        ),
                        SizedBox(height: 28 * s),
                        PillButton(
                          label: 'Voir mon mot',
                          icon: Icons.visibility_rounded,
                          light: true,
                          fontSize: 32,
                          scale: s,
                          onPressed: game.reveal,
                        ),
                      ],
                    ),
                    // 0 - 0 says nothing yet: the scores come after a turn.
                    if (game.turnsPlayed > 0) ...[
                      SizedBox(width: 96 * s),
                      _Scores(game: game, scale: s),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Secret extends StatelessWidget {
  const _Secret({
    required this.widget,
    required this.game,
    required this.scale,
  });

  final TurnGameScreen widget;
  final TurnGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Container(
      color: AppColors.background,
      padding: _pagePadding(context, s),
      child: _WithMenu(
        game: game,
        scale: s,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: [
              _Task(info: widget.info, scale: s),
              SizedBox(height: 8 * s),
              Text(
                'THÈME : ${game.theme.toUpperCase()}',
                style: appText(
                  26 * s,
                  color: AppColors.muted,
                  letterSpacing: 3 * s,
                ),
              ),
              SizedBox(height: 12 * s),
              Text(
                game.word,
                textAlign: TextAlign.center,
                style: appText(96 * s, weight: 800, height: 1.05),
              ),
              if (widget.secretDetail case final detail?) ...[
                SizedBox(height: 16 * s),
                detail(context, game, s),
              ],
              SizedBox(height: 16 * s),
              Text(
                'Cet écran ne s\'affiche pas sur la télé.',
                style: appText(24 * s, weight: 500, color: AppColors.faint),
              ),
              SizedBox(height: 40 * s),
              Row(
                children: [
                  PillButton(
                    label: 'Changer de mot',
                    scale: s,
                    onPressed: game.changeWord,
                  ),
                  SizedBox(width: 24 * s),
                  PillButton(
                    label: 'C\'est parti',
                    icon: Icons.play_arrow_rounded,
                    light: true,
                    fontSize: 32,
                    scale: s,
                    onPressed: game.start,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Playing extends StatefulWidget {
  const _Playing({
    required this.widget,
    required this.game,
    required this.clock,
    required this.scale,
  });

  final TurnGameScreen widget;
  final TurnGame game;
  final AnimationController clock;
  final double scale;

  @override
  State<_Playing> createState() => _PlayingState();
}

class _PlayingState extends State<_Playing> {
  /// True while the player holds "Revoir mon mot".
  bool _peeking = false;
  bool _held = false;

  Future<void> _startPeek() async {
    _held = true;
    // The TV goes black before the word is drawn.
    await SecureScreen.enable();
    if (mounted && _held) setState(() => _peeking = true);
  }

  Future<void> _endPeek() async {
    _held = false;
    if (!mounted) return;
    setState(() => _peeking = false);
    // The word is gone from the screen before the TV gets it back.
    await WidgetsBinding.instance.endOfFrame;
    if (!_held) await SecureScreen.disable();
  }

  @override
  void dispose() {
    if (_held) SecureScreen.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final widget = this.widget.widget;
    final game = this.widget.game;
    final clock = this.widget.clock;
    final s = this.widget.scale;
    final insets = MediaQuery.paddingOf(context);
    final edge = insets.left > insets.right ? insets.left : insets.right;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 290 * s + edge,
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
              // The word card already says what to do.
              if (!widget.showWord) ...[
                SizedBox(height: 8 * s),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _GameTitle(info: widget.info, scale: s),
                ),
              ],
              Expanded(
                child: widget.clockInBand
                    ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 12 * s),
                        // Shrinks on a phone, where the band is short.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _Clock(
                            clock: clock,
                            seconds: game.turnSeconds,
                            scale: s,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              if (!widget.showWord) ...[
                _PeekButton(
                  peeking: _peeking,
                  scale: s,
                  onStart: _startPeek,
                  onEnd: _endPeek,
                ),
                SizedBox(height: 16 * s),
              ],
              SizedBox(
                width: double.infinity,
                child: PillButton(
                  label: 'Trouvé, +1',
                  light: true,
                  fontSize: 28,
                  scale: s,
                  onPressed: game.foundWord,
                ),
              ),
              SizedBox(height: 16 * s),
              SizedBox(
                width: double.infinity,
                child: PillButton(
                  label: widget.chainWords ? 'Passer' : 'Abandon',
                  fontSize: 24,
                  scale: s,
                  onPressed: widget.chainWords ? game.passWord : game.timeUp,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              24 * s,
              insets.top + 24 * s,
              edge + 24 * s,
              insets.bottom + 24 * s,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (widget.clockInBand)
                  widget.playArea(context, game, s)
                else
                  Column(
                    children: [
                      Expanded(
                        flex: 5,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _Clock(
                            clock: clock,
                            seconds: game.turnSeconds,
                            scale: s * 1.3,
                          ),
                        ),
                      ),
                      SizedBox(height: 16 * s),
                      Expanded(
                        flex: 6,
                        child: widget.showWord
                            ? _WordCard(widget: widget, game: game, scale: s)
                            : widget.playArea(context, game, s),
                      ),
                    ],
                  ),
                if (widget.chainWords)
                  Align(
                    alignment: Alignment.topRight,
                    child: Text(
                      '${game.foundThisTurn} trouvé${game.foundThisTurn > 1 ? 's' : ''}',
                      style: appText(36 * s, weight: 800),
                    ),
                  ),
                if (_peeking) _PeekWord(widget: widget, game: game, scale: s),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Shows the word only while the finger stays on it.
class _PeekButton extends StatelessWidget {
  const _PeekButton({
    required this.peeking,
    required this.scale,
    required this.onStart,
    required this.onEnd,
  });

  final bool peeking;
  final double scale;
  final VoidCallback onStart;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Semantics(
      button: true,
      label: 'Revoir mon mot',
      // A Listener reacts at once, a tap gesture waits 100 ms.
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) => onStart(),
        onPointerUp: (_) => onEnd(),
        onPointerCancel: (_) => onEnd(),
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(minHeight: 64 * s < 44 ? 44 : 64 * s),
          padding: EdgeInsets.symmetric(horizontal: 12 * s),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.muted, width: 2),
            color: peeking ? AppColors.muted.withValues(alpha: 0.3) : null,
          ),
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              peeking ? 'Mot affiché' : 'Maintenir : mon mot',
              style: appText(22 * s, weight: 600),
            ),
          ),
        ),
      ),
    );
  }
}

/// The word and its detail for the player, all along the turn.
class _WordCard extends StatelessWidget {
  const _WordCard({
    required this.widget,
    required this.game,
    required this.scale,
  });

  final TurnGameScreen widget;
  final TurnGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            _Task(info: widget.info, scale: s),
            SizedBox(height: 8 * s),
            Text(
              'THÈME : ${game.theme.toUpperCase()}',
              style: appText(
                24 * s,
                color: AppColors.muted,
                letterSpacing: 3 * s,
              ),
            ),
            SizedBox(height: 4 * s),
            Text(game.word, style: appText(88 * s, weight: 800, height: 1.05)),
            if (widget.secretDetail case final detail?) ...[
              SizedBox(height: 16 * s),
              detail(context, game, s),
            ],
          ],
        ),
      ),
    );
  }
}

/// The word over the play area, while the TV is black.
class _PeekWord extends StatelessWidget {
  const _PeekWord({
    required this.widget,
    required this.game,
    required this.scale,
  });

  final TurnGameScreen widget;
  final TurnGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(24 * s),
      ),
      padding: EdgeInsets.all(24 * s),
      alignment: Alignment.center,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            Text(game.word, style: appText(96 * s, weight: 800)),
            if (widget.secretDetail case final detail?) ...[
              SizedBox(height: 16 * s),
              detail(context, game, s),
            ],
          ],
        ),
      ),
    );
  }
}

class _Clock extends StatelessWidget {
  const _Clock({
    required this.clock,
    required this.seconds,
    required this.scale,
  });

  final AnimationController clock;
  final int seconds;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return AnimatedBuilder(
      animation: clock,
      builder: (context, _) {
        final left = (seconds * (1 - clock.value)).ceil();
        final hurry = left <= 10;
        return SizedBox(
          width: 190 * s,
          height: 190 * s,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: 1 - clock.value,
                strokeWidth: 14 * s,
                strokeCap: StrokeCap.round,
                color: hurry ? const Color(0xFFE89A9F) : AppColors.text,
                backgroundColor: AppColors.text.withValues(alpha: 0.12),
              ),
              Center(
                child: Text(
                  '$left',
                  style: appText(80 * s, weight: 800, height: 1),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.game, required this.scale});

  final TurnGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final next = game.team == Team.blue ? Team.red : Team.blue;
    return Container(
      color: game.found ? game.team.band : AppColors.background,
      padding: _pagePadding(context, s),
      child: _WithMenu(
        game: game,
        scale: s,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.chainWords
                        ? 'Temps écoulé'
                        : game.found
                        ? 'Trouvé ! +1'
                        : 'Temps écoulé',
                    style: appText(72 * s, weight: 800, height: 1.05),
                  ),
                  SizedBox(height: 12 * s),
                  if (game.chainWords)
                    Text(
                      game.foundThisTurn == 0
                          ? 'Aucun mot trouvé'
                          : '+${game.foundThisTurn} pour l\'${game.team.name.toLowerCase()}',
                      style: appText(48 * s, weight: 800),
                    )
                  else ...[
                    Text(
                      'Le mot était :',
                      style: appText(28 * s, color: AppColors.muted),
                    ),
                    Text(game.word, style: appText(48 * s, weight: 800)),
                  ],
                  SizedBox(height: 36 * s),
                  PillButton(
                    label: 'Au tour de l\'${next.name.toLowerCase()}',
                    icon: Icons.arrow_forward_rounded,
                    light: true,
                    fontSize: 30,
                    scale: s,
                    onPressed: game.nextTurn,
                  ),
                ],
              ),
              SizedBox(width: 96 * s),
              _Scores(game: game, scale: s),
            ],
          ),
        ),
      ),
    );
  }
}
