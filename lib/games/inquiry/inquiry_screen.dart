import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../sounds.dart';
import '../../theme.dart';
import '../../widgets/block.dart';
import '../../widgets/deal_page.dart';
import '../../widgets/name_grid.dart';
import '../../widgets/paper_card.dart';
import '../../widgets/players_page.dart';
import '../../widgets/table_page.dart';
import '../../words/word_kind.dart';
import '../../words/word_stock.dart';
import '../game_info.dart';
import 'inquiry_cases.dart';
import 'inquiry_game.dart';

/// Only the cards are secret: the TV mirrors the clues and the vote.
class InquiryScreen extends StatefulWidget {
  const InquiryScreen({super.key, this.random});

  /// Injected by tests.
  final Random? random;

  @override
  State<InquiryScreen> createState() => _InquiryScreenState();
}

class _InquiryScreenState extends State<InquiryScreen> {
  /// Null while the players write their names.
  InquiryGame? _game;
  bool _peeking = false;

  void _start(List<String> names) => setState(
    () => _game = InquiryGame(
      names: names,
      random: widget.random,
      freshCase: () => WordStock.shared.take(WordKind.inquiry)?.word,
    ),
  );

  void _changePlayers() {
    final game = _game;
    setState(() => _game = null);
    game?.dispose();
  }

  void _showClue(InquiryGame game) {
    game.showClue();
    Sound.card.play();
  }

  void _accuse(InquiryGame game, int player) {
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
        info: inquiryInfo,
        fewest: InquiryGame.fewestPlayers,
        onStart: _start,
      );
    }
    final s = scaleOf(context, designHeight: 600);
    Widget cardOf(int player, double scale) => _card(game, player, scale);
    if (_peeking) {
      return PeekPage(
        info: inquiryInfo,
        names: game.names,
        cardOf: cardOf,
        onDone: () => setState(() => _peeking = false),
      );
    }
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) => switch (game.phase) {
        InquiryPhase.deal => DealPage(
          info: inquiryInfo,
          names: game.names,
          players: [for (var i = 0; i < game.names.length; i++) i],
          cardOf: cardOf,
          doneLabel: 'Ouvrir l\'enquête',
          onDone: game.endDeal,
        ),
        InquiryPhase.clues => TablePage(
          info: inquiryInfo,
          child: _clues(game, s),
        ),
        InquiryPhase.vote => TablePage(
          info: inquiryInfo,
          child: _vote(game, s),
        ),
        InquiryPhase.result => TablePage(
          info: inquiryInfo,
          child: _result(game, s),
        ),
      },
    );
  }

  Widget _card(InquiryGame game, int player, double s) {
    final role = game.roleOf(player);
    final seen = game.sightings[player];
    final accomplice = game.accomplice;
    return RoleCard(
      title: switch (role) {
        InquiryRole.innocent => 'Innocent',
        InquiryRole.culprit => 'Coupable',
        InquiryRole.accomplice => 'Complice',
      },
      icon: inquiryInfo.icon,
      // The same colour for all: it can be seen from the side.
      color: inquiryInfo.color,
      scale: s,
      children: [
        Text(
          switch (role) {
            InquiryRole.innocent => 'Dis toujours la vérité.',
            InquiryRole.culprit =>
              accomplice == null
                  ? 'Mens pour ne pas te faire prendre.'
                  : 'Mens. Ton complice : ${game.names[accomplice]}.',
            InquiryRole.accomplice =>
              'Protège ${game.names[game.culprit]}. Tu peux mentir.',
          },
          textAlign: TextAlign.center,
          style: appText(30 * s, weight: 800, color: AppColors.alert),
        ),
        SizedBox(height: 10 * s),
        for (final kind in TraitKind.values)
          Text(
            '${kind.you} ${game.traits[player][kind]}',
            style: appText(30 * s, color: AppColors.ink, height: 1.35),
          ),
        SizedBox(height: 12 * s),
        Text(
          'Tu as vu ceci :',
          style: appText(24 * s, weight: 600, color: AppColors.inkMuted),
        ),
        Text(
          '${game.names[seen.player]} ${seen.kind.they} '
          '${game.traits[seen.player][seen.kind]}',
          textAlign: TextAlign.center,
          style: appText(30 * s, weight: 800, color: AppColors.ink),
        ),
      ],
    );
  }

  Widget _clues(InquiryGame game, double s) => Column(
    children: [
      SizedBox(
        width: 1100 * s,
        child: Text(
          game.mystery,
          textAlign: TextAlign.center,
          style: appText(48 * s, weight: 800, height: 1.15),
        ),
      ),
      SizedBox(height: 22 * s),
      Row(
        children: [
          for (final (index, kind) in game.clues.indexed)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10 * s),
              child: _Clue(
                number: index + 1,
                text: index < game.cluesShown
                    ? 'Le coupable ${kind.they} '
                          '${game.traits[game.culprit][kind]}'
                    : null,
                scale: s,
              ),
            ),
        ],
      ),
      SizedBox(height: 18 * s),
      SizedBox(
        width: 1060 * s,
        child: Text(
          game.cluesShown == 0
              ? game.accomplice == null
                    ? 'Les innocents disent la vérité, le coupable ment.'
                    : 'Les innocents disent la vérité, le coupable et son '
                          'complice mentent.'
              : '${game.clues[game.cluesShown - 1].question} Si tu as vu '
                    'autre chose, dis-le !',
          textAlign: TextAlign.center,
          style: appText(30 * s, weight: 600, color: AppColors.muted),
        ),
      ),
      SizedBox(height: 20 * s),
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
            label: game.allCluesShown
                ? 'Accuser'
                : 'Révéler l\'indice ${game.cluesShown + 1}',
            icon: game.allCluesShown
                ? Icons.gavel_rounded
                : Icons.search_rounded,
            color: AppColors.paper,
            fontSize: 32,
            scale: s,
            onPressed: game.allCluesShown ? game.vote : () => _showClue(game),
          ),
        ],
      ),
    ],
  );

  Widget _vote(InquiryGame game, double s) => Column(
    children: [
      Text(
        'À trois, montrez le coupable du doigt',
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
        label: 'Égalité, on en reparle',
        icon: Icons.refresh_rounded,
        scale: s,
        onPressed: game.talkAgain,
      ),
    ],
  );

  Widget _result(InquiryGame game, double s) {
    final culprit = game.names[game.culprit];
    final accomplice = game.accomplice;
    final winners = [culprit, if (accomplice != null) game.names[accomplice]];
    return Column(
      children: [
        Text(
          game.caught ? 'Affaire résolue !' : 'Le coupable s\'échappe !',
          style: appText(64 * s, weight: 800, color: inquiryInfo.color),
        ),
        Text(
          'Le coupable, c\'était $culprit',
          style: appText(44 * s, weight: 800),
        ),
        if (accomplice != null)
          Text(
            'Son complice : ${game.names[accomplice]}',
            style: appText(32 * s, weight: 600, color: AppColors.muted),
          ),
        SizedBox(height: 4 * s),
        Text(
          game.caught
              ? '+1 pour chaque innocent'
              : '+2 pour ${winners.join(' et ')}',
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
              label: 'Nouvelle enquête',
              icon: Icons.arrow_forward_rounded,
              color: AppColors.paper,
              fontSize: 32,
              scale: s,
              onPressed: game.nextCase,
            ),
          ],
        ),
      ],
    );
  }
}

/// A clue on the table, face down until it is revealed.
class _Clue extends StatelessWidget {
  const _Clue({required this.number, required this.text, required this.scale});

  final int number;
  final String? text;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final text = this.text;
    return Opacity(
      opacity: text == null ? 0.55 : 1,
      child: PaperCard(
        scale: s,
        radius: 20,
        padding: EdgeInsets.symmetric(horizontal: 18 * s, vertical: 12 * s),
        child: SizedBox(
          width: 300 * s,
          height: 130 * s,
          child: Column(
            children: [
              Text(
                'Indice $number',
                style: appText(22 * s, color: AppColors.inkMuted),
              ),
              Expanded(
                child: Center(
                  child: text == null
                      ? Icon(
                          Icons.help_rounded,
                          size: 56 * s,
                          color: AppColors.ink,
                        )
                      : Text(
                          text,
                          textAlign: TextAlign.center,
                          style: appText(
                            27 * s,
                            weight: 800,
                            color: AppColors.ink,
                            height: 1.2,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
