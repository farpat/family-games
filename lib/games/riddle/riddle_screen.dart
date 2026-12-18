import 'package:material_ui/material_ui.dart';

import '../../sounds.dart';
import '../../theme.dart';
import '../../voice.dart';
import '../../widgets/block.dart';
import '../../widgets/paper_card.dart';
import '../../widgets/table_page.dart';
import '../game_info.dart';
import '../team.dart';
import 'riddle_game.dart';

/// Every clue is said aloud. The clues stay on the screen, between the two
/// teams: the first team that finds presses its button.
class RiddleScreen extends StatefulWidget {
  const RiddleScreen({super.key});

  @override
  State<RiddleScreen> createState() => _RiddleScreenState();
}

class _RiddleScreenState extends State<RiddleScreen> {
  late final RiddleGame _game = RiddleGame(say: Voice.say, silence: Voice.stop);

  /// The voice does not go on behind another app.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _game.pause);
    _game.start();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _game.dispose();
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
          'Ce téléphone n\'a pas de voix française : un joueur lit à voix '
          'haute.',
          textAlign: TextAlign.center,
          style: appText(22 * s, weight: 600, color: AppColors.muted),
        ),
      ],
      SizedBox(height: 16 * s),
      if (game.over)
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
        // At the end, the button would give points twice.
        Opacity(
          opacity: game.over ? 0.35 : 1,
          child: BlockButton(
            label: 'Trouvé !',
            color: team.buzzer,
            fontSize: 30,
            verticalPadding: 22,
            scale: s,
            onPressed: () {
              if (game.over) return;
              Sound.found.play();
              game.found(team);
            },
          ),
        ),
      ],
    );
  }
}
