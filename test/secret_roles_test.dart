import 'dart:math';

import 'package:family_games/games/impostor/impostor_game.dart';
import 'package:family_games/games/impostor/impostor_words.dart';
import 'package:family_games/games/inquiry/inquiry_cases.dart';
import 'package:family_games/games/inquiry/inquiry_game.dart';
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

  group('inquiry', () {
    for (var count = 4; count <= 10; count++) {
      test('a case with $count players can be solved', () {
        for (var seed = 0; seed < 200; seed++) {
          final game = InquiryGame(names: players(count), random: Random(seed));
          expect(game.accomplice != null, count >= 7);
          expect(game.accomplice, isNot(game.culprit));
          final others = [
            for (var i = 0; i < count; i++)
              if (i != game.culprit) game.traits[i],
          ];
          final truth = game.traits[game.culprit];
          for (final kind in TraitKind.values) {
            // A clue alone never names the culprit.
            expect(others.any((other) => other[kind] == truth[kind]), isTrue);
          }
          // All the clues together do.
          expect(
            others.any(
              (other) =>
                  TraitKind.values.every((kind) => other[kind] == truth[kind]),
            ),
            isFalse,
          );
          // Everybody is seen once, never by themselves.
          expect({for (final s in game.sightings) s.player}, hasLength(count));
          for (final (index, seen) in game.sightings.indexed) {
            expect(seen.player, isNot(index));
            if (seen.player == game.culprit) {
              expect(game.roleOf(index), InquiryRole.innocent);
            }
          }
        }
      });
    }

    test('the vote waits for every clue', () {
      final game = InquiryGame(names: players(4))..endDeal();
      game.vote();
      expect(game.phase, InquiryPhase.clues);
      for (var i = 0; i < 4; i++) {
        game.showClue();
      }
      game.vote();
      expect(game.cluesShown, 3);
      expect(game.phase, InquiryPhase.vote);
    });

    test('the culprit and the accomplice win together', () {
      final game = InquiryGame(names: players(7), random: Random(1))..endDeal();
      for (var i = 0; i < 3; i++) {
        game.showClue();
      }
      game.vote();
      // The group falls for the accomplice.
      game.accuse(game.accomplice!);
      expect(game.scores[game.culprit], 2);
      expect(game.scores[game.accomplice!], 2);
      expect(total(game.scores), 4);
      game.nextCase();
      expect(game.cluesShown, 0);
      expect(game.phase, InquiryPhase.deal);
    });

    test('the bank passes the check of the AI words', () {
      for (final text in inquiryCases) {
        expect(
          checkCard(WordKind.inquiry, SecretWord('Farce', text))?.word,
          text,
        );
      }
    });
  });
}
