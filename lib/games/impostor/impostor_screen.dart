import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../player_names.dart';
import '../../sounds.dart';
import '../../theme.dart';
import '../../widgets/block.dart';
import '../../widgets/deal_page.dart';
import '../../widgets/name_grid.dart';
import '../../widgets/table_page.dart';
import '../../words/word_kind.dart';
import '../../words/played_cards.dart';
import '../../words/word_stock.dart';
import '../game_info.dart';
import 'impostor_game.dart';
import 'players_page.dart';

/// Only the cards are secret: the TV mirrors every other page.
class ImpostorScreen extends StatefulWidget {
  const ImpostorScreen({super.key, this.random});

  /// Injected by tests.
  final Random? random;

  @override
  State<ImpostorScreen> createState() => _ImpostorScreenState();
}

class _ImpostorScreenState extends State<ImpostorScreen> {
  /// Null while the players write their names.
  ImpostorGame? _game;
  bool _peeking = false;

  /// Kept when the players change, even with no name typed.
  late List<String> _typedNames = PlayerNames.shared.load();

  /// Kept when the players change, null for the advised number.
  int? _chosenTours;

  void _start(List<String> typed, int tours, int? chosenTours) => setState(() {
    _typedNames = typed;
    _chosenTours = chosenTours;
    // With no name, the next evening starts with the usual players.
    PlayerNames.shared.save(typed.every((name) => name.isEmpty) ? [] : typed);
    _game = ImpostorGame(
      names: cleanNames(typed),
      tours: tours,
      random: widget.random,
      played: PlayedCards.saved(impostorInfo.art.name),
      freshPair: () => WordStock.shared.take(WordKind.impostor),
    );
  });

  void _changePlayers() {
    final game = _game;
    setState(() => _game = null);
    game?.dispose();
  }

  void _accuse(ImpostorGame game, int player) {
    game.accuse(player);
    (game.caught ? Sound.win : Sound.gong).play();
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
        names: _typedNames,
        tours: _chosenTours,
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
        ImpostorPhase.wrong => TablePage(
          info: impostorInfo,
          child: _wrong(game, s),
        ),
        ImpostorPhase.result => TablePage(
          info: impostorInfo,
          child: _result(game, s),
        ),
      },
    );
  }

  Widget _card(ImpostorGame game, int player, double s) {
    return RoleCard(
      title: 'Ton mot secret',
      icon: impostorInfo.icon,
      color: impostorInfo.color,
      scale: s,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            game.wordOf(player),
            style: appText(80 * s, weight: 800, color: AppColors.ink),
          ),
        ),
        SizedBox(height: 10 * s),
        Text(
          'Un joueur a un mot proche du mot des autres. C\'est peut-être toi !',
          textAlign: TextAlign.center,
          style: appText(26 * s, weight: 600, color: AppColors.inkMuted),
        ),
      ],
    );
  }

  Widget _talk(ImpostorGame game, double s) => Column(
    children: [
      Text(switch (game) {
        ImpostorGame(tours: 1) => 'Un seul tour, puis on vote',
        _ when game.tour == game.tours => 'Dernier tour',
        _ => 'Tour ${game.tour} sur ${game.tours}',
      }, style: appText(40 * s, weight: 700, color: impostorInfo.color)),
      Text(
        '${game.names[game.first]} commence',
        style: appText(68 * s, weight: 800),
      ),
      SizedBox(height: 48 * s),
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
        names: [for (final player in game.playersIn) game.names[player]],
        scale: s,
        onPick: (index) => _accuse(game, game.playersIn[index]),
      ),
      SizedBox(height: 26 * s),
      BlockButton(
        label: 'Égalité, on refait ce tour',
        icon: Icons.refresh_rounded,
        scale: s,
        onPressed: game.talkAgain,
      ),
    ],
  );

  /// The words stay secret: the impostor may not know their role yet.
  Widget _wrong(ImpostorGame game, double s) {
    final player = game.names[game.accused!];
    return Column(
      children: [
        Text(
          'Raté, ce n\'était pas $player !',
          style: appText(60 * s, weight: 800, color: impostorInfo.color),
        ),
        SizedBox(height: 8 * s),
        Text(
          '$player sort de la manche, sans dire son mot.',
          style: appText(36 * s, weight: 600),
        ),
        SizedBox(height: 40 * s),
        BlockButton(
          label: 'Tour suivant',
          icon: Icons.arrow_forward_rounded,
          color: AppColors.paper,
          fontSize: 34,
          scale: s,
          onPressed: game.nextTour,
        ),
      ],
    );
  }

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
          'Son mot : ${game.decoy}. Le mot des autres : ${game.word}.',
          style: appText(32 * s, weight: 600, color: AppColors.muted),
        ),
        SizedBox(height: 4 * s),
        Text(
          game.caught
              ? '+1 pour chacun des autres joueurs'
              : '+2 pour $impostor',
          style: appText(34 * s, weight: 700),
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
