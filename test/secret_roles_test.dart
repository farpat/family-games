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
        final game = ImpostorGame(names: players(5), random: Random(seed));
        final words = [for (var i = 0; i < 5; i++) game.wordOf(i)];
        expect(words.where((word) => word == game.word), hasLength(4));
        expect(words[game.impostor], game.decoy);
        expect(game.decoy, isNot(game.word));
      }
    });

    test('the impostor can have no word', () {
      final game = ImpostorGame(names: players(3), closeWord: false);
      expect(game.wordOf(game.impostor), isNull);
    });

    test('a found impostor gives a point to the others', () {
      final game = ImpostorGame(names: players(4))
        ..endDeal()
        ..vote()
        ..talkAgain()
        ..vote();
      game.accuse(game.impostor);
      expect(game.scores[game.impostor], 0);
      expect(total(game.scores), 3);
      // A second tap changes nothing.
      game.accuse(game.impostor);
      expect(total(game.scores), 3);
    });

    test('a free impostor gets two points, then a new pair is drawn', () {
      final game = ImpostorGame(names: players(4))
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
