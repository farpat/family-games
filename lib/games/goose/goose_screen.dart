import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../sounds.dart';
import '../../theme.dart';
import '../../words/played_cards.dart';
import '../../widgets/block.dart';
import '../../widgets/game_card.dart';
import '../../widgets/menu_button.dart';
import '../../widgets/paper_card.dart';
import '../game_info.dart';
import '../team.dart';
import 'goose_board.dart';
import 'goose_cards.dart';
import 'goose_game.dart';

/// A race on a goose board. Nothing is secret: the TV mirrors the phone.
class GooseScreen extends StatefulWidget {
  const GooseScreen({
    super.key,
    this.squares = 40,
    this.alone = false,
    this.random,
  });

  final int squares;
  final bool alone;

  /// Injected by tests.
  final Random? random;

  @override
  State<GooseScreen> createState() => _GooseScreenState();
}

class _GooseScreenState extends State<GooseScreen> {
  static const _faceTime = Duration(milliseconds: 90);
  static const _faces = 9;
  static const _stepTime = Duration(milliseconds: 300);

  late final GooseGame _game = GooseGame(
    squares: widget.squares,
    alone: widget.alone,
    random: widget.random,
    played: PlayedCards.saved(gooseInfo.art.name),
  );
  Timer? _timer;

  /// The face on top, also while the die rolls. 0: no dot yet.
  int _face = 0;
  bool _rolling = false;

  /// The team of the last roll: the next team gets a blank die.
  Team? _dieTeam;

  void _roll() {
    if (_game.phase != GoosePhase.ready) return;
    _dieTeam = _game.team;
    _game.roll();
    Sound.start.play();
    setState(() => _rolling = true);
    _timer = Timer.periodic(_faceTime, (timer) {
      final last = timer.tick >= _faces;
      setState(() {
        // Always another face: the die never seems to stop.
        _face = last ? _game.die : _face % 6 + 1;
        _rolling = !last;
      });
      if (!last) return;
      timer.cancel();
      _timer = Timer.periodic(_stepTime, _walk);
    });
  }

  void _walk(Timer timer) {
    _game.step();
    if (_game.phase == GoosePhase.moving) {
      Sound.tile.play();
      return;
    }
    timer.cancel();
    (switch ((_game.phase, _game.news)) {
      (GoosePhase.won, _) => Sound.win,
      (_, GooseNews.goose) => Sound.goose,
      (_, GooseNews.well) => Sound.gong,
      _ => Sound.tile,
    }).play();
  }

  void _choose(ChallengeKind kind) {
    _game.choose(kind);
    Sound.card.play();
  }

  void _changeCard() {
    _game.changeCard();
    Sound.card.play();
  }

  void _judge(bool success) {
    _game.judge(success: success);
    (success ? Sound.found : Sound.wrong).play();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = scaleOf(context, designHeight: 600);
    final insets = MediaQuery.paddingOf(context);
    final edge = max(insets.left, insets.right);
    return Scaffold(
      body: ListenableBuilder(
        listenable: _game,
        builder: (context, _) {
          final game = _game;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 240),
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
                      child: MenuButton(
                        scale: s,
                        asksToLeave:
                            game.hasMoved && game.phase != GoosePhase.won,
                        loss: 'Les pions reviendront au départ.',
                      ),
                    ),
                    SizedBox(height: 12 * s),
                    Text(game.team.name, style: appText(28 * s)),
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: _roll,
                              child: AnimatedRotation(
                                turns: _rolling ? 1 : 0,
                                duration: _rolling
                                    ? _faceTime * _faces
                                    : Duration.zero,
                                child: _Die(
                                  face: _dieTeam == game.team ? _face : 0,
                                  scale: s,
                                ),
                              ),
                            ),
                            SizedBox(height: 28 * s),
                            // Keeps its place: the die does not jump.
                            SizedBox(
                              width: double.infinity,
                              height: 84 * s,
                              child: game.phase == GoosePhase.ready
                                  ? BlockButton(
                                      label: 'Lancer le dé',
                                      color: AppColors.paper,
                                      scale: s,
                                      onPressed: _roll,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GameTable(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          24 * s,
                          insets.top + 18 * s,
                          edge + 24 * s,
                          insets.bottom + 18 * s,
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 44 * s,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    _newsOf(game),
                                    style: appText(30 * s, weight: 800),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 6 * s),
                            Expanded(
                              child: GooseBoard(game: game, scale: s),
                            ),
                          ],
                        ),
                      ),
                      if (_panel(game, s) case final panel?)
                        ColoredBox(
                          color: AppColors.feltShade.withValues(alpha: 0.82),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              32 * s,
                              insets.top + 24 * s,
                              edge + 32 * s,
                              insets.bottom + 24 * s,
                            ),
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: panel,
                              ),
                            ),
                          ),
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

  String _newsOf(GooseGame game) {
    final about = "l'${game.newsTeam.name.toLowerCase()}";
    final text = switch (game.news) {
      GooseNews.none => "Au tour de l'${game.team.name.toLowerCase()}",
      GooseNews.success => 'Bien joué, $about !',
      GooseNews.failure => 'Raté, $about recule de ${game.lost} cases',
      GooseNews.goose => "L'oie porte chance : $about relance le dé",
      GooseNews.well => 'Plouf, $about tombe dans le puits et passera un tour',
    };
    final skipped = game.skipped;
    if (skipped == null) {
      // The band has changed colour: the title says why.
      return game.news == GooseNews.none || game.newsTeam == game.team
          ? text
          : "${text.endsWith('!') ? text : '$text.'} Au tour de l'${game.team.name.toLowerCase()}";
    }
    final well = "Puits : l'${skipped.name.toLowerCase()} passe son tour";
    return game.news == GooseNews.none
        ? well
        : '${text.endsWith('!') ? text : '$text.'} $well';
  }

  Widget? _panel(GooseGame game, double s) => switch (game.phase) {
    GoosePhase.ready || GoosePhase.moving => null,
    GoosePhase.choosing => _Choice(scale: s, onChoose: _choose),
    GoosePhase.challenge => _ChallengePanel(
      challenge: game.challenge!,
      judge: game.team.other,
      scale: s,
      onJudge: _judge,
      onChange: game.canChangeCard ? _changeCard : null,
    ),
    GoosePhase.won => Column(
      children: [
        Text(
          "L'${game.team.name.toLowerCase()} gagne la course !",
          style: appText(60 * s, weight: 800),
        ),
        SizedBox(height: 32 * s),
        BlockButton(
          label: 'Nouvelle course',
          icon: Icons.replay_rounded,
          color: AppColors.paper,
          fontSize: 32,
          scale: s,
          onPressed: game.restart,
        ),
      ],
    ),
  };
}

class _Choice extends StatelessWidget {
  const _Choice({required this.scale, required this.onChoose});

  final double scale;
  final void Function(ChallengeKind kind) onChoose;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Column(
      children: [
        Text('Action ou vérité ?', style: appText(60 * s, weight: 800)),
        SizedBox(height: 36 * s),
        Row(
          children: [
            for (final kind in ChallengeKind.values)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14 * s),
                child: BlockButton(
                  label: kind.label,
                  icon: _iconOf(kind),
                  color: _colorOf(kind),
                  fontSize: 46,
                  verticalPadding: 34,
                  scale: s,
                  onPressed: () => onChoose(kind),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

IconData _iconOf(ChallengeKind kind) => switch (kind) {
  ChallengeKind.action => Icons.directions_run_rounded,
  ChallengeKind.truth => Icons.chat_bubble_rounded,
};

Color _colorOf(ChallengeKind kind) => switch (kind) {
  ChallengeKind.action => gooseInfo.color,
  ChallengeKind.truth => const Color(0xFFB9D3EA),
};

class _ChallengePanel extends StatelessWidget {
  const _ChallengePanel({
    required this.challenge,
    required this.judge,
    required this.scale,
    required this.onJudge,
    required this.onChange,
  });

  final Challenge challenge;
  final Team judge;
  final double scale;
  final void Function(bool success) onJudge;

  /// Null once the team has changed its card.
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Column(
      children: [
        PaperCard(
          scale: s,
          child: SizedBox(
            width: 760 * s,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  color: _colorOf(challenge.kind),
                  padding: EdgeInsets.symmetric(vertical: 12 * s),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        challenge.together
                            ? Icons.groups_rounded
                            : Icons.person_rounded,
                        size: 38 * s,
                        color: AppColors.ink,
                      ),
                      SizedBox(width: 12 * s),
                      Text(
                        challenge.kind.label,
                        style: appText(
                          32 * s,
                          weight: 800,
                          color: AppColors.ink,
                        ),
                      ),
                      if (challenge.level > 1) ...[
                        SizedBox(width: 12 * s),
                        Semantics(
                          label: 'Niveau ${challenge.level} sur 3',
                          child: Row(
                            children: [
                              for (var i = 1; i < challenge.level; i++)
                                Icon(
                                  Icons.local_fire_department_rounded,
                                  size: 38 * s,
                                  color: AppColors.ink,
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(40 * s, 26 * s, 40 * s, 26 * s),
                  child: Column(
                    children: [
                      Text(
                        challenge.text,
                        textAlign: TextAlign.center,
                        style: appText(
                          48 * s,
                          weight: 800,
                          color: AppColors.ink,
                          height: 1.15,
                        ),
                      ),
                      if (challenge.rule case final rule?) ...[
                        SizedBox(height: 16 * s),
                        Text(
                          rule,
                          textAlign: TextAlign.center,
                          style: appText(
                            25 * s,
                            weight: 600,
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 20 * s),
        Text("L'${judge.name.toLowerCase()} juge", style: appText(28 * s)),
        SizedBox(height: 12 * s),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (onChange case final onChange?) ...[
              BlockButton(
                label: 'Autre carte',
                icon: Icons.refresh_rounded,
                fontSize: 30,
                scale: s,
                onPressed: onChange,
              ),
              SizedBox(width: 20 * s),
            ],
            BlockButton(
              label: 'Raté, recule de ${challenge.penalty}',
              icon: Icons.close_rounded,
              color: AppColors.alert,
              fontSize: 30,
              scale: s,
              onPressed: () => onJudge(false),
            ),
            SizedBox(width: 20 * s),
            BlockButton(
              label: 'Réussi',
              icon: Icons.check_rounded,
              color: AppColors.paper,
              fontSize: 30,
              scale: s,
              onPressed: () => onJudge(true),
            ),
          ],
        ),
      ],
    );
  }
}

class _Die extends StatelessWidget {
  const _Die({required this.face, required this.scale});

  final int face;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Semantics(
      label: face == 0 ? 'Dé' : 'Dé : $face',
      child: Block(
        scale: s,
        thickness: 10,
        radius: 30,
        child: SizedBox.square(
          dimension: 150 * s,
          child: face == 0
              // Not thrown yet: it asks to be thrown.
              ? Center(
                  child: Text(
                    '?',
                    style: appText(
                      90 * s,
                      weight: 800,
                      color: AppColors.inkMuted,
                      height: 1,
                    ),
                  ),
                )
              : CustomPaint(painter: _Pips(face)),
        ),
      ),
    );
  }
}

class _Pips extends CustomPainter {
  const _Pips(this.face);

  final int face;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.ink;
    final side = size.shortestSide;
    for (final (x, y) in [
      if (face.isOdd) (0.5, 0.5),
      if (face >= 2) ...[(0.26, 0.26), (0.74, 0.74)],
      if (face >= 4) ...[(0.74, 0.26), (0.26, 0.74)],
      if (face == 6) ...[(0.26, 0.5), (0.74, 0.5)],
    ]) {
      canvas.drawCircle(Offset(x * side, y * side), side * 0.095, paint);
    }
  }

  @override
  bool shouldRepaint(_Pips old) => old.face != face;
}
