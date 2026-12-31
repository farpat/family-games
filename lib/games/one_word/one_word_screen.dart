import 'package:material_ui/material_ui.dart';

import '../../ears.dart';
import '../../sounds.dart';
import '../../theme.dart';
import '../../widgets/block.dart';
import '../../widgets/deal_page.dart';
import '../../widgets/paper_card.dart';
import '../../widgets/table_page.dart';
import '../../words/word_kind.dart';
import '../../words/played_cards.dart';
import '../../words/word_stock.dart';
import '../game_info.dart';
import '../team.dart';
import 'one_word_game.dart';

/// The phone shows the word to the player who gives the clues, then lies on
/// the table: it listens to the answers and keeps the score.
class OneWordScreen extends StatefulWidget {
  const OneWordScreen({super.key, this.game});

  /// Injected by tests.
  final OneWordGame? game;

  @override
  State<OneWordScreen> createState() => _OneWordScreenState();
}

class _OneWordScreenState extends State<OneWordScreen> {
  late final OneWordGame _game =
      widget.game ??
      OneWordGame(
        listen: Ears.listen,
        played: PlayedCards.saved(oneWordInfo.art.name),
        freshWord: () => WordStock.shared.take(WordKind.oneWord),
      );

  int _wrongs = 0;
  OneWordPhase _phase = OneWordPhase.deal;

  /// True while a player who forgot the word sees it again.
  bool _peeking = false;

  void _onGameChanged() {
    if (_game.wrongs > _wrongs) Sound.wrong.play();
    _wrongs = _game.wrongs;
    if (_game.phase == _phase) return;
    _phase = _game.phase;
    if (_phase == OneWordPhase.result) {
      final sound = _game.winner != null
          ? Sound.win
          : _game.scorer != null
          ? Sound.found
          : Sound.gong;
      sound.play();
    }
  }

  @override
  void initState() {
    super.initState();
    _game.addListener(_onGameChanged);
    Ears.prepare();
    _game.start();
  }

  @override
  void dispose() {
    Ears.stop();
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
        if (game.phase == OneWordPhase.deal) {
          return DealPage(
            // A new page for each word: the deal starts again.
            key: ValueKey(game.word),
            info: oneWordInfo,
            names: [for (final team in Team.values) team.name],
            players: [game.turn.index],
            cardOf: (_, scale) => _card(game, scale),
            doneLabel: 'On joue',
            tvColor: game.turn.band,
            onDone: game.play,
          );
        }
        if (_peeking && game.phase == OneWordPhase.clue) {
          return DealPage(
            info: oneWordInfo,
            names: [for (final team in Team.values) team.name],
            players: [game.turn.index],
            cardOf: (_, scale) => _card(game, scale),
            doneLabel: 'Reprendre la partie',
            tvColor: game.turn.band,
            onDone: () => setState(() => _peeking = false),
          );
        }
        return TablePage(
          info: oneWordInfo,
          shrinks: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TeamSide(game: game, team: Team.blue, scale: s),
              SizedBox(width: 24 * s),
              Expanded(
                child: game.phase == OneWordPhase.clue
                    ? _Clue(
                        game: game,
                        scale: s,
                        onPeek: () => setState(() => _peeking = true),
                      )
                    : _Result(game: game, scale: s),
              ),
              SizedBox(width: 24 * s),
              _TeamSide(game: game, team: Team.red, scale: s),
            ],
          ),
        );
      },
    );
  }

  Widget _card(OneWordGame game, double s) => RoleCard(
    title: 'Le mot secret',
    icon: oneWordInfo.icon,
    color: oneWordInfo.color,
    scale: s,
    children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          game.word,
          style: appText(80 * s, weight: 800, color: AppColors.ink),
        ),
      ),
    ],
  );
}

Widget _button(
  String label,
  IconData icon,
  VoidCallback onPressed,
  double s, {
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

/// The team that plays, the points at stake and the answer.
class _Clue extends StatelessWidget {
  const _Clue({required this.game, required this.scale, required this.onPeek});

  final OneWordGame game;
  final double scale;

  /// The player who gives the clues forgot the word.
  final VoidCallback onPeek;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final team = game.turn;
    final List<Widget> buttons;
    if (game.listening) {
      buttons = [];
    } else if (game.unheard) {
      buttons = [
        _button('Répéter', Icons.mic_rounded, game.hear, s),
        SizedBox(width: 16 * s),
        _button(
          'Raté',
          Icons.close_rounded,
          () {
            Sound.wrong.play();
            game.judge(right: false);
          },
          s,
          color: AppColors.alert,
        ),
        SizedBox(width: 40 * s),
        _button(
          'Bonne réponse',
          Icons.check_rounded,
          () => game.judge(right: true),
          s,
          color: AppColors.paper,
        ),
      ];
    } else {
      buttons = [
        _button('Revoir le mot', Icons.visibility_rounded, onPeek, s),
        SizedBox(width: 16 * s),
        _button(
          'Indice interdit',
          Icons.block_rounded,
          () {
            Sound.wrong.play();
            game.forbidden();
          },
          s,
          color: AppColors.alert,
        ),
        SizedBox(width: 40 * s),
        _button(
          'Écouter la réponse',
          Icons.mic_rounded,
          game.hear,
          s,
          color: AppColors.paper,
        ),
      ];
    }
    return Column(
      children: [
        const Spacer(),
        Text(
          team.name,
          style: appText(64 * s, weight: 800, color: team.buzzer),
        ),
        SizedBox(height: 8 * s),
        Text(
          game.points == 1 ? '1 point' : '${game.points} points',
          style: appText(40 * s, weight: 700, color: oneWordInfo.color),
        ),
        SizedBox(height: 24 * s),
        SizedBox(
          height: 60 * s,
          child: Semantics(
            liveRegion: true,
            child: switch ((game.listening, game.unheard, game.wrongGuess)) {
              (true, _, _) => Icon(
                Icons.mic_rounded,
                size: 56 * s,
                color: team.buzzer,
                semanticLabel: 'Le téléphone écoute',
              ),
              (_, true, _) => Text('Rien entendu', style: _style(s)),
              (_, _, final guess?) => Text('Pas « $guess »', style: _style(s)),
              _ => null,
            },
          ),
        ),
        const Spacer(),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisSize: MainAxisSize.min, children: buttons),
        ),
      ],
    );
  }

  static TextStyle _style(double s) =>
      appText(34 * s, weight: 800, color: AppColors.muted);
}

/// The word, who scored, and the next word or the winner.
class _Result extends StatelessWidget {
  const _Result({required this.game, required this.scale});

  final OneWordGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final scorer = game.scorer;
    final winner = game.winner;
    return Column(
      children: [
        const Spacer(),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(game.word, style: appText(80 * s, weight: 800)),
        ),
        SizedBox(height: 12 * s),
        Text(
          switch ((winner, scorer)) {
            (final team?, _) => '${team.name} gagne !',
            (null, final team?) =>
              '${team.name} : +${game.points == 1 ? '1 point' : '${game.points} points'}',
            _ => '${game.turn.name} : 0 point',
          },
          textAlign: TextAlign.center,
          style: appText(
            40 * s,
            weight: 800,
            color: (winner ?? scorer)?.buzzer ?? AppColors.muted,
          ),
        ),
        const Spacer(),
        _button(
          winner != null ? 'Rejouer' : 'Mot suivant',
          winner != null ? Icons.replay_rounded : Icons.arrow_forward_rounded,
          game.next,
          s,
          color: AppColors.paper,
        ),
      ],
    );
  }
}

/// The score of a team, lit while it plays.
class _TeamSide extends StatelessWidget {
  const _TeamSide({
    required this.game,
    required this.team,
    required this.scale,
  });

  final OneWordGame game;
  final Team team;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final waits = game.phase == OneWordPhase.clue && game.turn != team;
    return Opacity(
      // The score stays easy to read.
      opacity: waits ? 0.7 : 1,
      child: Column(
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
        ],
      ),
    );
  }
}
