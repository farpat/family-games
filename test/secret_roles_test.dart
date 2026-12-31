import 'dart:math';

import 'package:family_games/games/impostor/impostor_game.dart';
import 'package:family_games/games/impostor/impostor_words.dart';
import 'package:family_games/player_names.dart';
import 'package:family_games/words/secret_word.dart';
import 'package:family_games/words/word_kind.dart';
import 'package:family_games/words/word_parser.dart';
import 'package:flutter_test/flutter_test.dart';

List<String> players(int count) => [for (var i = 0; i < count; i++) 'P$i'];

int total(List<int> scores) => scores.fold(0, (a, b) => a + b);

void main() {
  test('names are filled in and never twice the same', () {
    expect(cleanNames(['Léa', ' ', 'Léa', 'Tom ']), [
      'Léa',
      'Joueur 2',
      'Léa 2',
      'Tom',
    ]);
  });

  group('impostor', () {
    test('one player only has the close word', () {
      for (var seed = 0; seed < 50; seed++) {
        final game = ImpostorGame(
          names: players(5),
          tours: 2,
          random: Random(seed),
        );
        final words = [for (var i = 0; i < 5; i++) game.wordOf(i)];
        expect(words.where((word) => word == game.word), hasLength(4));
        expect(words[game.impostor], game.decoy);
        expect(game.decoy, isNot(game.word));
      }
    });

    test('a found impostor gives a point to the others', () {
      final game = ImpostorGame(names: players(4), tours: 2)
        ..endDeal()
        ..vote()
        ..talkAgain()
        ..vote();
      expect(game.tour, 1, reason: 'a draw does not use a tour');
      game.accuse(game.impostor);
      expect(game.scores[game.impostor], 0);
      expect(total(game.scores), 3);
      // A second tap changes nothing.
      game.accuse(game.impostor);
      expect(total(game.scores), 3);
    });

    test('there are more tours with more players', () {
      expect(
        [for (var count = 3; count <= 7; count++) ImpostorGame.toursFor(count)],
        [1, 2, 2, 3, 3],
      );
      // Two players left cannot vote.
      expect(ImpostorGame.tourChoices(3), [1]);
      expect(ImpostorGame.tourChoices(4), [1, 2]);
      expect(ImpostorGame.tourChoices(10), [1, 2, 3]);
    });

    test('a wrong vote puts the player out until the next round', () {
      final game = ImpostorGame(names: players(6), tours: 3)
        ..endDeal()
        ..vote();
      final impostor = game.impostor;
      final innocents = [
        for (var i = 0; i < 6; i++)
          if (i != impostor) i,
      ];

      game.accuse(innocents[0]);
      expect(game.phase, ImpostorPhase.wrong);
      expect(total(game.scores), 0);
      game.nextTour();
      expect(game.tour, 2);
      expect(game.playersIn, isNot(contains(innocents[0])));
      expect(game.playersIn, contains(game.first));

      // A player who is out cannot be pointed at.
      game
        ..vote()
        ..accuse(innocents[0]);
      expect(game.phase, ImpostorPhase.vote);

      game
        ..accuse(innocents[1])
        ..nextTour()
        ..vote()
        ..accuse(innocents[2]);
      expect(game.phase, ImpostorPhase.result);
      expect(game.scores[impostor], 2);

      game.nextRound();
      expect(game.tour, 1);
      expect(game.playersIn, hasLength(6));
    });

    test('an impostor found on the second tour gives a point to all', () {
      final game = ImpostorGame(names: players(5), tours: 2)
        ..endDeal()
        ..vote();
      game
        ..accuse((game.impostor + 1) % 5)
        ..nextTour()
        ..vote()
        ..accuse(game.impostor);
      expect(game.phase, ImpostorPhase.result);
      expect(game.scores[game.impostor], 0);
      expect(total(game.scores), 4);
    });

    test('a free impostor gets two points, then a new pair is drawn', () {
      final game = ImpostorGame(names: players(4), tours: 1)
        ..endDeal()
        ..vote();
      final impostor = game.impostor;
      final pair = {game.word, game.decoy};
      game.accuse((impostor + 1) % 4);
      expect(game.scores[impostor], 2);
      game.nextRound();
      expect(game.phase, ImpostorPhase.deal);
      expect({game.word, game.decoy}, isNot(pair));
    });

    test('the words of the AI come first', () {
      final fresh = [
        const SecretWord('Lieu', 'Lac', ['Étang']),
      ];
      final game = ImpostorGame(
        names: players(3),
        tours: 1,
        freshPair: () => fresh.isEmpty ? null : fresh.removeLast(),
      );
      expect({game.word, game.decoy}, {'Lac', 'Étang'});
    });

    test('the bank passes the check of the AI words', () {
      for (final pair in impostorBank) {
        expect(
          checkCard(WordKind.impostor, pair)?.forbidden,
          pair.forbidden,
          reason: pair.word,
        );
      }
    });
  });
}
