import 'package:family_games/games/one_word/one_word_game.dart';
import 'package:family_games/games/one_word/one_word_words.dart';
import 'package:family_games/games/team.dart';
import 'package:family_games/words/secret_word.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  OneWordGame game() {
    final game = OneWordGame(
      freshWord: () => const SecretWord('Lieu', 'Plage'),
    );
    addTearDown(game.dispose);
    return game
      ..start()
      ..play();
  }

  test('a word of the AI comes before the bank', () {
    final fresh = [const SecretWord('Lieu', 'Phare')];
    final oneWord = OneWordGame(
      freshWord: () => fresh.isEmpty ? null : fresh.removeLast(),
    );
    addTearDown(oneWord.dispose);
    oneWord.start();
    expect(oneWord.word, 'Phare');
    expect(oneWord.phase, OneWordPhase.deal);
    oneWord.start();
    expect(oneWordBank.map((card) => card.word), contains(oneWord.word));
  });

  test('the word found at the first clue gives all the points', () {
    final oneWord = game()..found();
    expect(oneWord.phase, OneWordPhase.result);
    expect(oneWord.scorer, Team.blue);
    expect(oneWord.scores, {Team.blue: 5, Team.red: 0});
  });

  test('each clue spent gives one point less to the same team', () {
    final oneWord = game()..miss();
    expect((oneWord.turn, oneWord.points), (Team.blue, 4));
    oneWord.miss();
    expect((oneWord.turn, oneWord.points), (Team.blue, 3));
    oneWord.found();
    expect(oneWord.scores, {Team.blue: 3, Team.red: 0});
  });

  test('a forbidden clue loses the word', () {
    final oneWord = game()..forbidden();
    expect((oneWord.phase, oneWord.scorer), (OneWordPhase.result, null));
    expect(oneWord.scores, {Team.blue: 0, Team.red: 0});
  });

  test('after the last clue, the team scores nothing', () {
    final oneWord = game();
    for (var clue = 0; clue < OneWordGame.firstPoints; clue++) {
      oneWord.miss();
    }
    expect(oneWord.phase, OneWordPhase.result);
    expect(oneWord.scorer, isNull);
    expect(oneWord.scores, {Team.blue: 0, Team.red: 0});
  });

  test('the other team plays the next word', () {
    final oneWord = game()..found();
    oneWord.next();
    expect(oneWord.phase, OneWordPhase.deal);
    expect(oneWord.turn, Team.red);
  });

  test('the goal wins once both teams played as many words', () {
    final oneWord = game();
    oneWord.scores[Team.blue] = OneWordGame.goal - 5;
    oneWord.found();
    // Red still plays its word.
    expect(oneWord.winner, isNull);
    oneWord
      ..next()
      ..play()
      ..found();
    expect(oneWord.winner, Team.blue);
    oneWord.next();
    expect(oneWord.winner, isNull);
    expect(oneWord.scores, {Team.blue: 0, Team.red: 0});
  });

  test('a tie at the goal plays on', () {
    final oneWord = game();
    oneWord.scores[Team.blue] = OneWordGame.goal - 5;
    oneWord.scores[Team.red] = OneWordGame.goal - 5;
    oneWord
      ..found()
      ..next()
      ..play()
      ..found();
    expect(oneWord.winner, isNull);
  });

  test('every word of the bank is one word, once', () {
    final words = [for (final card in oneWordBank) card.word];
    expect(words.toSet(), hasLength(words.length));
    expect(words.where((word) => word.contains(' ')), isEmpty);
  });
}
