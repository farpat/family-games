import 'package:material_ui/material_ui.dart';

import '../../ears.dart';
import '../../sounds.dart';
import '../../theme.dart';
import '../../voice.dart';
import '../../widgets/block.dart';
import '../../widgets/buzzer.dart';
import '../../widgets/heard_word.dart';
import '../../widgets/paper_card.dart';
import '../../widgets/table_page.dart';
import '../../words/word_kind.dart';
import '../../words/played_cards.dart';
import '../../words/word_stock.dart';
import '../game_info.dart';
import '../team.dart';
import 'riddle_game.dart';

/// Every clue is said aloud. The clues stay on the screen, between the two
/// teams: the first team that finds buzzes and says its answer.
class RiddleScreen extends StatefulWidget {
  const RiddleScreen({super.key, this.game});

  /// Injected by tests.
  final RiddleGame? game;

  @override
  State<RiddleScreen> createState() => _RiddleScreenState();
}

class _RiddleScreenState extends State<RiddleScreen> {
  late final RiddleGame _game =
      widget.game ??
      RiddleGame(
        say: Voice.say,
        silence: Voice.stop,
        listen: Ears.listen,
        stopListening: Ears.stop,
        played: PlayedCards.saved(riddleInfo.art.name),
        freshRiddle: () => switch (WordStock.shared.take(WordKind.riddle)) {
          final card? => card,
          null => null,
        },
      );

  int _scored = 0;

  void _onGameChanged() {
    final scored = _game.scores.values.fold(0, (sum, score) => sum + score);
    if (scored > _scored) Sound.found.play();
    _scored = scored;
  }

  /// The voice does not go on behind another app.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _game.pause);
    _game.addListener(_onGameChanged);
    Ears.prepare();
    _game.start();
  }

  @override
  void dispose() {
    Ears.stop();
    _lifecycle.dispose();
    _game.removeListener(_onGameChanged);
    if (widget.game == null) _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = scaleOf(context, designHeight: 600);
    return ListenableBuilder(
      listenable: _game,
      builder: (context, _) {
        final game = _game;
        return TablePage(
          info: riddleInfo,
          shrinks: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TeamSide(game: game, team: Team.blue, scale: s),
              SizedBox(width: 24 * s),
              Expanded(child: _middle(game, s)),
              SizedBox(width: 24 * s),
              _TeamSide(game: game, team: Team.red, scale: s),
            ],
          ),
        );
      },
    );
  }

  Widget _middle(RiddleGame game, double s) => Column(
    children: [
      Text(game.theme, style: appText(34 * s, weight: 800)),
      SizedBox(height: 4 * s),
      Text(
        game.over
            ? 'La réponse'
            : 'Indice ${game.index + 1} sur ${game.clueCount} : '
                  '${game.points == 1 ? '1 point' : '${game.points} points'}',
        style: appText(28 * s, color: riddleInfo.color),
      ),
      SizedBox(height: 12 * s),
      // Three clues and the answer: on a small phone they get smaller.
      Expanded(
        child: LayoutBuilder(
          builder: (context, box) => Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: box.maxWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (index, clue) in game.shownClues.indexed)
                      Padding(
                        padding: EdgeInsets.only(bottom: 8 * s),
                        child: Text(
                          clue,
                          textAlign: TextAlign.center,
                          style: appText(
                            // The last clue is the biggest.
                            index == game.index && !game.over ? 40 * s : 28 * s,
                            weight: 800,
                            height: 1.15,
                            color: index == game.index && !game.over
                                ? AppColors.text
                                : AppColors.faint,
                          ),
                        ),
                      ),
                    if (game.over)
                      Text(
                        game.text,
                        textAlign: TextAlign.center,
                        style: appText(36 * s, weight: 800, height: 1.15),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      SizedBox(height: 12 * s),
      _ClueClock(game: game, scale: s),
      if (!game.hasVoice) ...[
        SizedBox(height: 8 * s),
        Text(
          'Cet appareil n\'a pas de voix française : un joueur lit à voix '
          'haute.',
          textAlign: TextAlign.center,
          style: appText(22 * s, weight: 600, color: AppColors.muted),
        ),
      ],
      SizedBox(height: 16 * s),
      if (game.buzzed case final team?)
        _Answer(game: game, team: team, scale: s)
      else if (game.over)
        BlockButton(
          label: 'Devinette suivante',
          icon: Icons.arrow_forward_rounded,
          color: AppColors.paper,
          fontSize: 36,
          verticalPadding: 22,
          scale: s,
          onPressed: game.start,
        )
      else
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              BlockButton(
                label: game.paused ? 'Reprendre' : 'Pause',
                icon: game.paused
                    ? Icons.play_arrow_rounded
                    : Icons.pause_rounded,
                fontSize: 28,
                verticalPadding: 22,
                scale: s,
                onPressed: game.paused ? game.resume : game.pause,
              ),
              SizedBox(width: 16 * s),
              BlockButton(
                label: 'Indice suivant',
                icon: Icons.skip_next_rounded,
                fontSize: 28,
                verticalPadding: 22,
                scale: s,
                onPressed: game.skip,
              ),
            ],
          ),
        ),
    ],
  );
}

/// After a buzz: the phone says what it heard, the players decide.
class _Answer extends StatelessWidget {
  const _Answer({required this.game, required this.team, required this.scale});

  final RiddleGame game;
  final Team team;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    Widget button(
      String label,
      IconData icon,
      VoidCallback onPressed, {
      Color color = AppColors.wood,
    }) => BlockButton(
      label: label,
      icon: icon,
      color: color,
      fontSize: 28,
      verticalPadding: 22,
      scale: s,
      onPressed: onPressed,
    );
    final heard = game.heard;
    final Widget title;
    if (game.revealed) {
      title = Text('C\'était : ${game.answer}', style: _style(s));
    } else if (game.listening) {
      title = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.mic_rounded, size: 44 * s, color: team.buzzer),
          SizedBox(width: 8 * s),
          Text('${team.name} : votre réponse ?', style: _style(s)),
        ],
      );
    } else if (heard != null) {
      title = HeardWord(word: heard, isRight: game.isRight, scale: s);
    } else {
      title = Text('Pas entendu', style: _style(s));
    }
    final isRight = game.isRight ?? false;
    final buttons = [
      if (!game.listening && !game.revealed && !isRight) ...[
        button('Répéter', Icons.mic_rounded, game.listenAgain),
        SizedBox(width: 16 * s),
      ],
      button('Raté', Icons.close_rounded, () {
        Sound.wrong.play();
        game.miss();
      }, color: AppColors.alert),
      SizedBox(width: 40 * s),
      // Nobody at the table knows the answer: they see it before they judge.
      if (game.revealed || isRight)
        button(
          'Trouvé',
          Icons.check_rounded,
          () => game.found(team),
          color: AppColors.paper,
        )
      else
        button(
          'Voir la réponse',
          Icons.visibility_rounded,
          game.reveal,
          color: AppColors.paper,
        ),
    ];
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(liveRegion: true, child: title),
          SizedBox(height: 12 * s),
          Row(mainAxisSize: MainAxisSize.min, children: buttons),
        ],
      ),
    );
  }

  static TextStyle _style(double s) => appText(34 * s, weight: 800);
}

/// The time left before the next clue, as a bar that empties.
class _ClueClock extends StatelessWidget {
  const _ClueClock({required this.game, required this.scale});

  final RiddleGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    Widget bar(double value) => ClipRRect(
      borderRadius: BorderRadius.circular(6 * s),
      child: LinearProgressIndicator(
        value: value,
        minHeight: 10 * s,
        color: riddleInfo.color,
        backgroundColor: Colors.white12,
      ),
    );
    return SizedBox(
      width: 420 * s,
      child: game.counting
          ? TweenAnimationBuilder<double>(
              key: ValueKey(game.clock),
              tween: Tween(begin: 1, end: 0),
              duration: RiddleGame.thinking,
              builder: (context, value, _) => bar(value),
            )
          // While the voice speaks, and at the end.
          : Opacity(opacity: game.over ? 0 : 1, child: bar(1)),
    );
  }
}

/// The score of a team and its button for the answer.
class _TeamSide extends StatelessWidget {
  const _TeamSide({
    required this.game,
    required this.team,
    required this.scale,
  });

  final RiddleGame game;
  final Team team;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Column(
      children: [
        Text(team.name, style: appText(24 * s)),
        SizedBox(height: 8 * s),
        PaperCard(
          scale: s,
          radius: 18,
          child: SizedBox(
            width: 150 * s,
            height: 104 * s,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${game.scores[team]}',
                style: appText(
                  90 * s,
                  weight: 800,
                  height: 1.1,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ),
        const Spacer(),
        // At the end, while the other team answers, or after a wrong
        // answer, it waits.
        Opacity(
          opacity: game.buzzed == team || game.canBuzz(team) ? 1 : 0.35,
          child: Buzzer(
            team: team,
            scale: s * 0.8,
            onBuzz: () {
              if (!game.canBuzz(team)) return;
              (team == Team.blue ? Sound.buzzBlue : Sound.buzzRed).play();
              game.buzz(team);
            },
          ),
        ),
      ],
    );
  }
}
