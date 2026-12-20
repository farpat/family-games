import 'package:family_games/games/one_word/one_word_game.dart';
import 'package:family_games/games/one_word/one_word_words.dart';
import 'package:family_games/games/team.dart';
import 'package:family_games/words/secret_word.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  /// A game on [word], where the phone hears [answers] one after the other.
  OneWordGame game({
    String word = 'Plage',
    List<List<String>?> answers = const [],
  }) {
    final heard = [...answers];
    final game = OneWordGame(
      listen: () async => heard.isEmpty ? null : heard.removeAt(0),
      freshWord: () => SecretWord('Lieu', word),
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

  test('the phone gives the points when it hears the word', () async {
    final oneWord = game(
      answers: [
        ['je dirais la plage'],
      ],
    );
    await oneWord.hear();
    expect(oneWord.phase, OneWordPhase.result);
    expect(oneWord.scorer, Team.blue);
    expect(oneWord.scores, {Team.blue: 5, Team.red: 0});
  });

  test('each clue spent gives one point less to the same team', () async {
    final oneWord = game(
      answers: [
        ['sable'],
        ['mer'],
        ['plage'],
      ],
    );
    await oneWord.hear();
    expect(oneWord.wrongGuess, 'sable');
    expect(oneWord.wrongs, 1);
    expect((oneWord.turn, oneWord.points), (Team.blue, 4));
    await oneWord.hear();
    expect((oneWord.turn, oneWord.points), (Team.blue, 3));
    await oneWord.hear();
    expect(oneWord.scores, {Team.blue: 3, Team.red: 0});
  });

  test('a forbidden clue loses the word', () {
    final oneWord = game()..forbidden();
    expect((oneWord.phase, oneWord.scorer), (OneWordPhase.result, null));
    expect(oneWord.scores, {Team.blue: 0, Team.red: 0});
  });

  test('when the phone hears nothing, the players judge', () async {
    final oneWord = game(answers: [null, null]);
    await oneWord.hear();
    expect(oneWord.unheard, isTrue);
    oneWord.judge(right: false);
    expect((oneWord.turn, oneWord.points), (Team.blue, 4));
    await oneWord.hear();
    oneWord.judge(right: true);
    expect(oneWord.scores, {Team.blue: 4, Team.red: 0});
  });

  test('after the last clue, the team scores nothing', () async {
    final oneWord = game(
      answers: [
        for (var clue = 0; clue < OneWordGame.firstPoints; clue++) ['mer'],
      ],
    );
    for (var clue = 0; clue < OneWordGame.firstPoints; clue++) {
      await oneWord.hear();
    }
    expect(oneWord.phase, OneWordPhase.result);
    expect(oneWord.scorer, isNull);
    expect(oneWord.scores, {Team.blue: 0, Team.red: 0});
  });

  test('a late answer of the phone is forgotten', () async {
    final oneWord = game(
      answers: [
        ['plage'],
      ],
    );
    final hearing = oneWord.hear();
    oneWord.forbidden();
    await hearing;
    expect(oneWord.scorer, isNull);
    expect(oneWord.scores[Team.blue], 0);
  });

  test('the other team plays the next word', () {
    final oneWord = game()..judge(right: true);
    oneWord.next();
    expect(oneWord.phase, OneWordPhase.deal);
    expect(oneWord.turn, Team.red);
  });

  test('the goal wins once both teams played as many words', () {
    final oneWord = game();
    oneWord.scores[Team.blue] = OneWordGame.goal - 5;
    oneWord.judge(right: true);
    // Red still plays its word.
    expect(oneWord.winner, isNull);
    oneWord
      ..next()
      ..play()
      ..judge(right: true);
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
      ..judge(right: true)
      ..next()
      ..play()
      ..judge(right: true);
    expect(oneWord.winner, isNull);
  });

  test('every word of the bank is one word, once', () {
    final words = [for (final card in oneWordBank) card.word];
    expect(words.toSet(), hasLength(words.length));
    expect(words.where((word) => word.contains(' ')), isEmpty);
  });
}
