import 'dart:math';

import 'package:family_games/games/team.dart';
import 'package:family_games/games/turns/turn_game.dart';
import 'package:family_games/words/secret_word.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const bank = {
    'Animal': ['Chat', 'Chien'],
    'Objet': ['Clé'],
  };

  test('a found word scores for the playing team, then the turn passes', () {
    final game = TurnGame(bank: bank, random: Random(1));
    game.reveal();
    game.start();
    game.foundWord();
    expect(game.found, isTrue);
    expect(game.scoreOf(Team.blue), 1);
    game.nextTurn();
    expect(game.team, Team.red);
    expect(game.phase, TurnPhase.ready);
  });

  test('the end of the time gives no point', () {
    final game = TurnGame(bank: bank, random: Random(2));
    game.reveal();
    game.start();
    game.timeUp();
    expect(game.found, isFalse);
    expect(game.scoreOf(Team.blue), 0);
    expect(game.phase, TurnPhase.result);
  });

  test('chained words: found and passed words give a new one', () {
    final game = TurnGame(bank: bank, chainWords: true, random: Random(5));
    game.reveal();
    game.start();
    final first = game.word;
    game.foundWord();
    expect(game.phase, TurnPhase.playing);
    expect(game.word, isNot(first));
    final second = game.word;
    game.passWord();
    expect(game.word, isNot(second));
    expect(game.scoreOf(Team.blue), 1);
    game.timeUp();
    expect(game.foundThisTurn, 1);
    expect(game.found, isTrue);
    expect(game.phase, TurnPhase.result);
  });

  test('a forbidden word scores for the other team, with a new word', () {
    final game = TurnGame(bank: bank, chainWords: true, random: Random(7));
    game.reveal();
    game.start();
    final first = game.word;
    game.sayForbidden();
    expect(game.word, isNot(first));
    expect(game.scoreOf(Team.blue), 0);
    expect(game.scoreOf(Team.red), 1);
    expect(game.foulsThisTurn, 1);

    game.timeUp();
    game.nextTurn();
    game.reveal();
    game.start();
    expect(game.foulsThisTurn, 0);
  });

  test('every word comes once before any comes back', () {
    final game = TurnGame(bank: bank, random: Random(3));
    final seen = <String>{};
    game.reveal();
    seen.add(game.word);
    game.changeWord();
    seen.add(game.word);
    game.changeWord();
    seen.add(game.word);
    expect(seen, {'Chat', 'Chien', 'Clé'});
    expect(bank[game.theme], contains(game.word));
  });

  test('the clock does not start before the word was seen', () {
    final game = TurnGame(bank: bank, random: Random(4));
    game.start();
    game.foundWord();
    expect(game.phase, TurnPhase.ready);
    expect(game.scoreOf(Team.blue), 0);
  });

  test('plays the words of the AI first, then its bank', () {
    final fresh = [
      const SecretWord('Objet', 'Trottinette', ['Roues']),
    ];
    final game = TurnGame(
      bank: bank,
      chainWords: true,
      freshWord: () => fresh.isEmpty ? null : fresh.removeAt(0),
      random: Random(6),
    );
    game.reveal();
    expect((game.theme, game.word), ('Objet', 'Trottinette'));
    expect(game.forbidden, ['Roues']);

    game.changeWord();
    expect(bank[game.theme], contains(game.word));
    expect(game.forbidden, isEmpty);
  });
}
