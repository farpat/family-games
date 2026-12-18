import 'dart:math';

import 'package:family_games/games/hangman/hangman_game.dart';
import 'package:family_games/games/team.dart';
import 'package:family_games/words/secret_word.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  HangmanGame gameWith(String word) =>
      HangmanGame(words: [SecretWord('Lieu', word)], random: Random(1));

  test('a letter without accent finds the letters with one', () {
    final game = gameWith('Île');
    game.call('I');
    expect(game.shown, ['Î', null, null]);
    game.call('L');
    game.call('E');
    expect(game.phase, HangmanPhase.won);
    expect(game.scoreOf(Team.blue), 1);
  });

  test('spaces, hyphens and apostrophes show from the start', () {
    final game = gameWith("Sous-marin d'or");
    expect(game.shown.where((char) => char != null).join(), "- '");
  });

  test('the man is hanged after the last error, with no point', () {
    final game = gameWith('Chat');
    for (final letter in 'BDEFGIJK'.split('')) {
      game.call(letter);
    }
    expect(game.errors, HangmanGame.maxErrors);
    expect(game.phase, HangmanPhase.lost);
    expect(game.scoreOf(Team.blue), 0);
    expect(game.shown, ['C', 'H', 'A', 'T']);
  });

  test('a letter called twice counts once', () {
    final game = gameWith('Chat');
    game.call('Z');
    game.call('Z');
    expect(game.errors, 1);
  });

  test('saying the word scores, then the other team plays', () {
    final game = gameWith('Chat');
    game.sayWord();
    expect(game.scoreOf(Team.blue), 1);
    game.nextWord();
    expect(game.team, Team.red);
    expect(game.phase, HangmanPhase.playing);
    expect(game.called, isEmpty);
  });

  test('undo takes back a wrong letter', () {
    final game = gameWith('Chat');
    expect(game.canUndo, isFalse);
    game.call('C');
    game.call('Z');
    game.undo();
    expect(game.errors, 0);
    expect(game.called, {'C'});
  });

  test('undo saves a man hanged by mistake', () {
    final game = gameWith('Chat');
    'BDEFGIJK'.split('').forEach(game.call);
    game.undo();
    expect(game.phase, HangmanPhase.playing);
    expect(game.errors, HangmanGame.maxErrors - 1);
  });

  test('undo takes back the point of a word said or completed', () {
    final game = gameWith('Chat');
    game.call('C');
    game.sayWord();
    game.undo();
    expect(game.scoreOf(Team.blue), 0);
    expect(game.shown, ['C', null, null, null]);

    'HAT'.split('').forEach(game.call);
    expect(game.scoreOf(Team.blue), 1);
    game.undo();
    expect(game.scoreOf(Team.blue), 0);
    expect(game.shown, ['C', 'H', 'A', null]);
  });

  test('undo stops at the start of the word', () {
    final game = gameWith('Chat');
    game.sayWord();
    game.nextWord();
    expect(game.canUndo, isFalse);
    game.undo();
    expect(game.scoreOf(Team.blue), 1);
  });

  test('a word does not come back before the others', () {
    final game = HangmanGame(
      words: [
        for (final word in ['Chat', 'Chien', 'Lapin'])
          SecretWord('Animal', word),
      ],
      random: Random(3),
    );
    final seen = <String>{game.word};
    for (var i = 0; i < 2; i++) {
      game.sayWord();
      game.nextWord();
      seen.add(game.word);
    }
    expect(seen, hasLength(3));
  });

  final bankWords = [for (final secret in hangmanWords) secret.word];

  test('no proper noun and no famous character in the hangman', () {
    expect(bankWords, isNot(contains('Tour Eiffel')));
    expect(bankWords, isNot(contains('Harry Potter')));
  });

  test('every hangman word can be found with the keyboard', () {
    for (final word in bankWords) {
      for (final char in word.split('')) {
        expect(
          baseLetter(char) != null || " -'".contains(char),
          isTrue,
          reason: '$char in $word',
        );
      }
    }
  });

  test('plays the words of the AI first, then its own', () {
    final fresh = [SecretWord('Véhicule', 'Trottinette')];
    final game = HangmanGame(
      words: [SecretWord('Animal', 'Chat')],
      freshWord: () => fresh.isEmpty ? null : fresh.removeAt(0),
    );
    expect((game.theme, game.word), ('Véhicule', 'Trottinette'));

    game.sayWord();
    game.nextWord();
    expect((game.theme, game.word), ('Animal', 'Chat'));
  });
}
