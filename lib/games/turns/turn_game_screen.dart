import 'package:material_ui/material_ui.dart';

import '../../secret_screen.dart';
import '../../sounds.dart';
import '../../theme.dart';
import '../../tv/tv_link.dart';
import '../../words/word_stock.dart';
import '../../widgets/block.dart';
import '../../widgets/clock_face.dart';
import '../../widgets/game_card.dart';
import '../../widgets/menu_button.dart';
import '../../widgets/paper_card.dart';
import '../../widgets/team_score.dart';
import '../../widgets/word_card.dart';
import '../game_info.dart';
import '../team.dart';
import 'turn_game.dart';
import 'word_banks.dart';

/// Builds a part of a turn: the canvas of a drawing, the forbidden words.
typedef PlayAreaBuilder =
    Widget Function(BuildContext context, TurnGame game, double scale);

/// Replaces the whole page of the turn. [clock] goes from 0 to 1.
typedef PlayingPageBuilder =
    Widget Function(
      BuildContext context,
      TurnGame game,
      Animation<double> clock,
      double scale,
    );

/// Shared screen of the turn games. One player reads a secret word that the
/// TV does not show, then mimes or draws it for the team.
class TurnGameScreen extends StatefulWidget {
  const TurnGameScreen({
    super.key,
    required this.info,
    required this.bank,
    required this.turnSeconds,
    this.playArea,
    this.resultArt,
    this.secretDetail,
    this.showsTheme = false,
    this.clockBeside = false,
    this.chainWords = false,
    this.foulLabel,
    this.showWord = false,
    this.hiddenFromTv = true,
    this.readyLabel = 'Voir mon mot',
    this.secretPage,
    this.playingPage,
    this.game,
  });

  /// The button that starts the turn of a team.
  final String readyLabel;

  /// Other pages than the shared ones, for a phone worn on the forehead.
  final PlayAreaBuilder? secretPage;
  final PlayingPageBuilder? playingPage;

  /// A turn goes on until the time is over, word after word.
  final bool chainWords;

  /// The button for a forbidden word said, null when no word is forbidden.
  final String? foulLabel;

  /// The player reads the word all along the turn (Tabou): the phone stays
  /// hidden from the TV, which gets the clock when it is a second screen.
  final bool showWord;

  /// False when the TV may show the word, like the phone.
  final bool hiddenFromTv;

  /// Puts the clock beside the play area, when the play area needs all its
  /// height (a drawing). Otherwise the clock sits big above the play area.
  final bool clockBeside;

  /// More for the player only, under the secret word (forbidden words).
  final PlayAreaBuilder? secretDetail;

  /// Name, icon and colour of the game, as on its menu card.
  final GameInfo info;
  final WordBank bank;

  /// Time of a turn until the players choose another one.
  final int turnSeconds;

  /// Null when the player keeps the word on screen ([showWord]).
  final PlayAreaBuilder? playArea;

  /// Beside the word at the end of a turn: what the player made (a drawing).
  final Widget? Function(BuildContext context, TurnGame game, double scale)?
  resultArt;

  /// True when the theme helps the team (Mimes). Elsewhere it would make
  /// the word too easy: nobody sees it.
  final bool showsTheme;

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
        freshWord: switch (widget.info.words) {
          null => null,
          final kind => () => WordStock.shared.take(kind),
        },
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

  /// What the TV shows instead of the phone.
  TvState get _board => (
    team: _game.team.name,
    teamColor: _game.team.band.toARGB32(),
    theme: widget.showsTheme ? _game.theme : '',
    secondsLeft: _secondsLeft,
    seconds: _game.turnSeconds,
    // One word a turn: no count to show.
    found: widget.chainWords ? _game.foundThisTurn : -1,
    playing: _game.phase == TurnPhase.playing,
    waiting: 'Le joueur lit son mot…',
  );

  /// True while the phone has a word that the TV must not show.
  bool get _wordShown =>
      widget.hiddenFromTv &&
      (_game.phase == TurnPhase.secret ||
          (_game.phase == TurnPhase.playing && widget.showWord));

  /// The TV board follows the turn while the word is on the phone.
  void _sendToTv() {
    if (_wordShown) TvLink.show(_board);
  }

  /// The TV is covered first, then the word is drawn.
  Future<void> _reveal() async {
    if (widget.hiddenFromTv) await SecretScreen.cover(_board);
    if (mounted) {
      _game.reveal();
    } else {
      await SecretScreen.uncover();
    }
  }

  int _shownFound = 0;
  int _shownFouls = 0;

  void _onGameChanged() {
    final foundOne = _game.foundThisTurn > _shownFound;
    _shownFound = _game.foundThisTurn;
    final newFoul = _game.foulsThisTurn > _shownFouls;
    _shownFouls = _game.foulsThisTurn;
    if (_game.phase == _shownPhase) {
      if (_shownPhase == TurnPhase.secret) Sound.card.play();
      // A found word in a chained turn, which goes on.
      if (foundOne) Sound.found.play();
      if (newFoul) Sound.wrong.play();
      _sendToTv();
      return;
    }
    _shownPhase = _game.phase;
    if (_shownPhase == TurnPhase.secret) Sound.card.play();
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
    if (_wordShown) {
      SecretScreen.cover(_board);
    } else {
      SecretScreen.uncover();
    }
  }

  @override
  void dispose() {
    SecretScreen.uncover();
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
          TurnPhase.ready => _Ready(
            widget: widget,
            game: _game,
            scale: s,
            onReveal: _reveal,
          ),
          TurnPhase.secret =>
            widget.secretPage?.call(context, _game, s) ??
                _Secret(widget: widget, game: _game, scale: s),
          TurnPhase.playing =>
            widget.playingPage?.call(context, _game, _clock, s) ??
                _Playing(
                  widget: widget,
                  game: _game,
                  clock: _clock,
                  scale: s,
                  board: () => _board,
                ),
          TurnPhase.result => _Result(
            game: _game,
            scale: s,
            art: widget.resultArt?.call(context, _game, s),
          ),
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
  const _Ready({
    required this.widget,
    required this.game,
    required this.scale,
    required this.onReveal,
  });

  final VoidCallback onReveal;

  final TurnGameScreen widget;
  final TurnGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return GameTable(
      color: game.team.band,
      child: Padding(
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
                          BlockButton(
                            label: widget.readyLabel,
                            icon: widget.secretPage == null
                                ? Icons.visibility_rounded
                                : Icons.play_arrow_rounded,
                            color: AppColors.paper,
                            fontSize: 32,
                            scale: s,
                            onPressed: onReveal,
                          ),
                        ],
                      ),
                      SizedBox(width: 96 * s),
                      ExcludeSemantics(
                        child: GestureDetector(
                          onTap: onReveal,
                          child: Transform.rotate(
                            angle: 0.04,
                            child: CardBack(info: widget.info, scale: s),
                          ),
                        ),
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
    return GameTable(
      child: Padding(
        padding: _pagePadding(context, s),
        child: _WithMenu(
          game: game,
          scale: s,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              children: [
                _cardOf(context, widget, game, s),
                SizedBox(height: 32 * s),
                Row(
                  children: [
                    BlockButton(
                      label: 'Changer de mot',
                      scale: s,
                      onPressed: game.changeWord,
                    ),
                    SizedBox(width: 24 * s),
                    BlockButton(
                      label: 'C\'est parti',
                      icon: Icons.play_arrow_rounded,
                      color: AppColors.paper,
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
    required this.board,
  });

  final TvState Function() board;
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
    await SecretScreen.cover(widget.board());
    if (mounted && _held) setState(() => _peeking = true);
  }

  void _endPeek() {
    _held = false;
    if (!mounted) return;
    setState(() => _peeking = false);
    SecretScreen.uncover();
  }

  @override
  void dispose() {
    if (_held) SecretScreen.uncover();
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
              const Spacer(),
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
                child: BlockButton(
                  label: 'Trouvé, +1',
                  color: AppColors.paper,
                  fontSize: 28,
                  scale: s,
                  onPressed: game.foundWord,
                ),
              ),
              // Far from "Trouvé": a wrong tap here ends the turn.
              SizedBox(height: 40 * s),
              SizedBox(
                width: double.infinity,
                child: BlockButton(
                  label: widget.chainWords ? 'Passer' : 'Abandon',
                  fontSize: 24,
                  scale: s,
                  onPressed: widget.chainWords ? game.passWord : game.timeUp,
                ),
              ),
              if (widget.foulLabel case final label?) ...[
                // Red: it gives a point to the other team.
                SizedBox(height: 24 * s),
                SizedBox(
                  width: double.infinity,
                  child: BlockButton(
                    label: label,
                    icon: Icons.block_rounded,
                    color: AppColors.alert,
                    fontSize: 24,
                    scale: s,
                    onPressed: game.sayForbidden,
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: GameTable(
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
                  if (widget.clockBeside)
                    Row(
                      children: [
                        Expanded(
                          child:
                              widget.playArea?.call(context, game, s) ??
                              const SizedBox.shrink(),
                        ),
                        SizedBox(width: 24 * s),
                        // Big enough to be read from the sofa.
                        SizedBox(
                          width: 220 * s,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _Clock(
                              clock: clock,
                              seconds: game.turnSeconds,
                              scale: s * 1.1,
                            ),
                          ),
                        ),
                      ],
                    )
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
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: _cardOf(context, widget, game, s),
                            ),
                          ),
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
                  if (_peeking)
                    // Hides the play area: the card has no room around it.
                    ColoredBox(
                      color: AppColors.feltShade,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _cardOf(context, widget, game, s),
                        ),
                      ),
                    ),
                ],
              ),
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
        child: Block(
          scale: s,
          thickness: 8,
          radius: 22,
          pressed: peeking ? 1 : 0,
          color: AppColors.wood,
          edgeColor: Color.lerp(AppColors.wood, Colors.black, 0.35)!,
          borderColor: AppColors.woodEdge,
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(minHeight: 64 * s < 44 ? 44 : 64 * s),
            padding: EdgeInsets.symmetric(horizontal: 12 * s),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                peeking ? 'Mot affiché' : 'Maintenir : mon mot',
                style: appText(22 * s, weight: 700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The card of the secret word, the same on every screen that shows it.
Widget _cardOf(
  BuildContext context,
  TurnGameScreen widget,
  TurnGame game,
  double s,
) => WordCard(
  info: widget.info,
  theme: widget.showsTheme ? game.theme : '',
  word: game.word,
  scale: s,
  detail: widget.secretDetail?.call(context, game, s),
);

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
    return AnimatedBuilder(
      animation: clock,
      builder: (context, _) => ClockFace(
        left: 1 - clock.value,
        secondsLeft: (seconds * (1 - clock.value)).ceil(),
        size: 200 * scale,
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.game, required this.scale, this.art});

  final TurnGame game;
  final double scale;
  final Widget? art;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final next = game.team.other;
    return GameTable(
      color: game.found ? game.team.band : AppColors.felt,
      child: Padding(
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
                    if (game.chainWords) ...[
                      Text(
                        game.foundThisTurn == 0
                            ? 'Aucun mot trouvé'
                            : '+${game.foundThisTurn} pour l\'${game.team.name.toLowerCase()}',
                        style: appText(48 * s, weight: 800),
                      ),
                      if (game.foulsThisTurn > 0)
                        Text(
                          'Mots tabous dits : +${game.foulsThisTurn} pour l\'${next.name.toLowerCase()}',
                          style: appText(28 * s, weight: 600),
                        ),
                    ] else ...[
                      Text(
                        'Le mot était :',
                        style: appText(28 * s, color: AppColors.muted),
                      ),
                      SizedBox(height: 8 * s),
                      PaperCard(
                        scale: s,
                        radius: 18,
                        padding: EdgeInsets.symmetric(
                          horizontal: 28 * s,
                          vertical: 10 * s,
                        ),
                        child: Text(
                          game.word,
                          style: appText(
                            48 * s,
                            weight: 800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                    SizedBox(height: 36 * s),
                    BlockButton(
                      label: 'Au tour de l\'${next.name.toLowerCase()}',
                      icon: Icons.arrow_forward_rounded,
                      color: AppColors.paper,
                      fontSize: 30,
                      scale: s,
                      onPressed: game.nextTurn,
                    ),
                  ],
                ),
                if (art case final art?) ...[
                  SizedBox(width: 56 * s),
                  SizedBox(height: 340 * s, child: art),
                ],
                SizedBox(width: 96 * s),
                _Scores(game: game, scale: s),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
