import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../sounds.dart';
import '../../theme.dart';
import '../../widgets/block.dart';
import '../../widgets/deal_page.dart';
import '../../widgets/name_grid.dart';
import '../../widgets/players_page.dart';
import '../../widgets/table_page.dart';
import '../../words/word_kind.dart';
import '../../words/word_stock.dart';
import '../game_info.dart';
import 'impostor_game.dart';

/// Only the cards are secret: the TV mirrors every other page.
class ImpostorScreen extends StatefulWidget {
  const ImpostorScreen({super.key, this.closeWord = true, this.random});

  final bool closeWord;

  /// Injected by tests.
  final Random? random;

  @override
  State<ImpostorScreen> createState() => _ImpostorScreenState();
}

class _ImpostorScreenState extends State<ImpostorScreen> {
  /// Null while the players write their names.
  ImpostorGame? _game;
  bool _peeking = false;

  void _start(List<String> names) => setState(
    () => _game = ImpostorGame(
      names: names,
      closeWord: widget.closeWord,
      random: widget.random,
      freshPair: () => WordStock.shared.take(WordKind.impostor),
    ),
  );

  void _changePlayers() {
    final game = _game;
    setState(() => _game = null);
    game?.dispose();
  }

  void _accuse(ImpostorGame game, int player) {
    game.accuse(player);
    (game.caught ? Sound.found : Sound.gong).play();
  }

  @override
  void dispose() {
    _game?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = _game;
    if (game == null) {
      return PlayersPage(
        info: impostorInfo,
        fewest: ImpostorGame.fewestPlayers,
        onStart: _start,
      );
    }
    final s = scaleOf(context, designHeight: 600);
    Widget cardOf(int player, double scale) => _card(game, player, scale);
    if (_peeking) {
      return PeekPage(
        info: impostorInfo,
        names: game.names,
        cardOf: cardOf,
        onDone: () => setState(() => _peeking = false),
      );
    }
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) => switch (game.phase) {
        ImpostorPhase.deal => DealPage(
          info: impostorInfo,
          names: game.names,
          players: [for (var i = 0; i < game.names.length; i++) i],
          cardOf: cardOf,
          doneLabel: 'Tout le monde a vu',
          onDone: game.endDeal,
        ),
        ImpostorPhase.talk => TablePage(
          info: impostorInfo,
          child: _talk(game, s),
        ),
        ImpostorPhase.vote => TablePage(
          info: impostorInfo,
          child: _vote(game, s),
        ),
        ImpostorPhase.result => TablePage(
          info: impostorInfo,
          child: _result(game, s),
        ),
      },
    );
  }

  Widget _card(ImpostorGame game, int player, double s) {
    final word = game.wordOf(player);
    return RoleCard(
      title: word == null ? 'Tu es l\'imposteur' : 'Ton mot secret',
      icon: impostorInfo.icon,
      color: impostorInfo.color,
      scale: s,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            word ?? 'Thème : ${game.theme}',
            style: appText(
              word == null ? 52 * s : 80 * s,
              weight: 800,
              color: AppColors.ink,
            ),
          ),
        ),
        SizedBox(height: 10 * s),
        Text(
          word == null
              ? 'Écoute les autres et fais semblant de connaître leur mot.'
              : game.closeWord
              ? 'Un joueur a un mot proche du mot des autres. C\'est '
                    'peut-être toi !'
              : 'Un joueur n\'a pas de mot : trouvez-le.',
          textAlign: TextAlign.center,
          style: appText(26 * s, weight: 600, color: AppColors.inkMuted),
        ),
      ],
    );
  }

  Widget _talk(ImpostorGame game, double s) => Column(
    children: [
      Text(
        '${game.names[game.first]} commence',
        style: appText(68 * s, weight: 800),
      ),
      SizedBox(height: 14 * s),
      SizedBox(
        width: 960 * s,
        child: Text(
          'Chacun son tour, dites un seul indice sur votre mot, sans le '
          'prononcer. Trop précis, vous aidez l\'imposteur. Trop vague, on '
          'vous soupçonne.',
          textAlign: TextAlign.center,
          style: appText(
            32 * s,
            weight: 600,
            color: AppColors.muted,
            height: 1.3,
          ),
        ),
      ),
      SizedBox(height: 10 * s),
      Text(
        'Faites deux tours de table, puis votez.',
        style: appText(32 * s, color: impostorInfo.color),
      ),
      SizedBox(height: 36 * s),
      Row(
        children: [
          BlockButton(
            label: 'Revoir ma carte',
            icon: Icons.visibility_rounded,
            fontSize: 28,
            scale: s,
            onPressed: () => setState(() => _peeking = true),
          ),
          SizedBox(width: 24 * s),
          BlockButton(
            label: 'On vote',
            icon: Icons.how_to_vote_rounded,
            color: AppColors.paper,
            fontSize: 34,
            scale: s,
            onPressed: game.vote,
          ),
        ],
      ),
    ],
  );

  Widget _vote(ImpostorGame game, double s) => Column(
    children: [
      Text(
        'À trois, montrez l\'imposteur du doigt',
        style: appText(52 * s, weight: 800),
      ),
      SizedBox(height: 8 * s),
      Text(
        'Puis touchez le nom du joueur le plus montré.',
        style: appText(30 * s, weight: 600, color: AppColors.muted),
      ),
      SizedBox(height: 30 * s),
      NameGrid(
        names: game.names,
        scale: s,
        onPick: (player) => _accuse(game, player),
      ),
      SizedBox(height: 26 * s),
      BlockButton(
        label: 'Égalité, encore un tour',
        icon: Icons.refresh_rounded,
        scale: s,
        onPressed: game.talkAgain,
      ),
    ],
  );

  Widget _result(ImpostorGame game, double s) {
    final impostor = game.names[game.impostor];
    return Column(
      children: [
        Text(
          game.caught ? 'Démasqué !' : 'L\'imposteur a gagné !',
          style: appText(64 * s, weight: 800, color: impostorInfo.color),
        ),
        Text(
          'L\'imposteur, c\'était $impostor',
          style: appText(44 * s, weight: 800),
        ),
        SizedBox(height: 10 * s),
        Text(
          game.closeWord
              ? 'Son mot : ${game.decoy}. Le mot des autres : ${game.word}.'
              : 'Le mot était : ${game.word}.',
          style: appText(32 * s, weight: 600, color: AppColors.muted),
        ),
        SizedBox(height: 4 * s),
        Text(
          game.caught
              ? '+1 pour chacun des autres joueurs'
              : '+2 pour $impostor',
          style: appText(28 * s),
        ),
        SizedBox(height: 22 * s),
        PlayerScores(names: game.names, scores: game.scores, scale: s),
        SizedBox(height: 26 * s),
        Row(
          children: [
            BlockButton(
              label: 'Changer les joueurs',
              icon: Icons.group_rounded,
              scale: s,
              onPressed: _changePlayers,
            ),
            SizedBox(width: 24 * s),
            BlockButton(
              label: 'Manche suivante',
              icon: Icons.arrow_forward_rounded,
              color: AppColors.paper,
              fontSize: 32,
              scale: s,
              onPressed: game.nextRound,
            ),
          ],
        ),
      ],
    );
  }
}
