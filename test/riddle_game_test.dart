import 'dart:async';

import 'package:family_games/games/riddle/riddle_game.dart';
import 'package:family_games/games/team.dart';
import 'package:family_games/games/riddle/riddles.dart';
import 'package:family_games/words/secret_word.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<String> said;

  RiddleGame game() {
    final game = RiddleGame(
      say: (text) async {
        said.add(text);
        return true;
      },
      silence: () {},
    );
    addTearDown(game.dispose);
    return game;
  }

  setUp(() => said = []);

  testWidgets('a riddle of the AI comes before the bank', (tester) async {
    final fresh = [
      const SecretWord('Espace', 'Saturne', [
        'Je flotterais',
        'Je suis géante',
        'Anneaux',
      ]),
    ];
    final riddle = RiddleGame(
      say: (text) async {
        said.add(text);
        return true;
      },
      silence: () {},
      freshRiddle: () => fresh.isEmpty ? null : fresh.removeLast(),
    );
    addTearDown(riddle.dispose);
    riddle.start();
    expect(riddle.answer, 'Saturne');
    expect(riddle.text, 'Je flotterais');
    // The voice says the theme before the first clue.
    expect(said.last, 'Devinette, thème : Espace. Je flotterais');
    riddle.start();
    expect(riddleBank.map((riddle) => riddle.word), contains(riddle.answer));
    expect(riddles[riddle.theme], contains(riddle.answer));
    await tester.pump();
  });

  testWidgets('a riddle goes to its end alone', (tester) async {
    final riddle = game()..start();
    await tester.pump();
    final clues = riddle.clueCount;
    for (var i = 0; i < clues; i++) {
      expect(riddle.over, isFalse);
      expect(riddle.index, i);
      await tester.pump(RiddleGame.thinking);
    }
    expect(riddle.over, isTrue);
    // Each clue once, then the answer.
    expect(said, hasLength(clues + 1));
    expect(said.toSet(), hasLength(clues + 1));
    await tester.pump(const Duration(minutes: 5));
    expect(said, hasLength(clues + 1));
  });

  testWidgets('a pause stops the clock and then says the clue again', (
    tester,
  ) async {
    final riddle = game()..start();
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    riddle.pause();
    await tester.pump(const Duration(minutes: 5));
    expect(riddle.index, 0);
    riddle.resume();
    await tester.pump();
    expect(said, hasLength(2));
    expect(said.first, said.last);
    await tester.pump(RiddleGame.thinking);
    expect(riddle.index, 1);
  });

  testWidgets('the end of a skipped text does not start the clock', (
    tester,
  ) async {
    final voices = <Completer<bool>>[];
    final riddle = RiddleGame(
      say: (_) {
        voices.add(Completer());
        return voices.last.future;
      },
      silence: () {},
    );
    addTearDown(riddle.dispose);
    riddle.start();
    await tester.pump(const Duration(minutes: 1));
    expect(riddle.index, 0, reason: 'the voice still speaks');
    riddle.skip();
    voices.first.complete(true);
    await tester.pump(const Duration(minutes: 1));
    expect(riddle.index, 1);
    voices.last.complete(true);
    await tester.pump();
    await tester.pump(RiddleGame.thinking);
    expect(riddle.index, 2);
  });

  testWidgets('a found riddle gives the answer', (tester) async {
    final riddle = game()..start();
    riddle.found(Team.blue);
    await tester.pump();
    expect(riddle.over, isTrue);
    expect(said.last, startsWith('Bravo, équipe bleue'));
  });

  testWidgets('fewer clues give more points', (tester) async {
    final riddle = game()..start();
    riddle.found(Team.blue);
    riddle
      ..start()
      ..skip()
      ..skip();
    expect(riddle.shownClues, hasLength(3));
    riddle.found(Team.red);
    // Found again at the end: no second point.
    riddle.found(Team.red);
    expect(riddle.scores, {Team.blue: 3, Team.red: 1});
    await tester.pump();
  });

  testWidgets('the clock runs only after the clue is said', (tester) async {
    final riddle = game()..start();
    expect(riddle.counting, isFalse);
    await tester.pump();
    expect(riddle.counting, isTrue);
    riddle.pause();
    expect(riddle.counting, isFalse);
  });

  RiddleGame hearing(List<List<String>?> answers) {
    final riddle = RiddleGame(
      say: (text) async {
        said.add(text);
        return true;
      },
      silence: () {},
      listen: () async => answers.removeAt(0),
    );
    addTearDown(riddle.dispose);
    return riddle;
  }

  testWidgets('a wrong answer costs nothing until the players say so', (
    tester,
  ) async {
    final riddle = hearing([
      ['euh je sais pas', 'oh'],
    ])..start();
    await tester.pump();
    riddle.buzz(Team.red);
    await tester.pump(const Duration(minutes: 1));
    expect(riddle.buzzed, Team.red);
    expect((riddle.heard, riddle.isRight), ('euh je sais pas', false));

    riddle.miss();
    await tester.pump();
    expect((riddle.buzzed, riddle.heard), (null, null));
    expect(riddle.counting, isTrue);
    expect(riddle.scores[Team.red], 0);
  });

  testWidgets('the players decide while the phone listens', (tester) async {
    for (final decide in [
      (RiddleGame riddle) => riddle.miss(),
      (RiddleGame riddle) => riddle.reveal(),
    ]) {
      final late = Completer<List<String>?>();
      var stops = 0;
      final riddle = RiddleGame(
        say: (_) async => true,
        silence: () {},
        listen: () => late.future,
        stopListening: () => stops++,
      )..start();
      addTearDown(riddle.dispose);
      riddle.buzz(Team.blue);
      decide(riddle);
      expect((riddle.listening, stops), (false, 1));
      late.complete(['trop tard']);
      await tester.pump();
      expect(riddle.heard, isNull);
    }
  });

  testWidgets('a team that answered wrong waits for the other one', (
    tester,
  ) async {
    final riddle = hearing([
      ['oh'],
      ['ah'],
      ['eh'],
    ])..start();
    await tester.pump();
    riddle.buzz(Team.red);
    await tester.pump();
    riddle.miss();
    expect(riddle.canBuzz(Team.red), isFalse);
    riddle.buzz(Team.red);
    expect(riddle.buzzed, isNull);
    // The other way round too.
    riddle.buzz(Team.blue);
    await tester.pump();
    riddle.miss();
    expect(
      (riddle.canBuzz(Team.red), riddle.canBuzz(Team.blue)),
      (true, false),
    );
    riddle.buzz(Team.red);
    await tester.pump();
    riddle.miss();
    expect(riddle.canBuzz(Team.red), isFalse);
    // A new riddle frees both teams.
    riddle.start();
    expect(riddle.canBuzz(Team.red), isTrue);
    await tester.pump();
  });

  testWidgets('when the phone hears nothing, the players choose', (
    tester,
  ) async {
    final riddle = hearing([null])..start();
    await tester.pump();
    riddle.buzz(Team.red);
    await tester.pump();
    expect(riddle.buzzed, Team.red);
    // The clock waits for the players.
    await tester.pump(const Duration(minutes: 1));
    expect(riddle.index, 0);

    riddle.miss();
    await tester.pump();
    expect(riddle.buzzed, isNull);
    expect(riddle.canBuzz(Team.red), isFalse);
    expect(said.last, said.first);
  });

  testWidgets('the phone knows the answer among what it heard', (tester) async {
    final heard = <List<String>?>[];
    final riddle = hearing(heard)..start();
    await tester.pump();
    final sentence = 'je crois que c\'est ${riddle.answer.toUpperCase()}';
    heard.add(['oh', sentence]);
    riddle.buzz(Team.blue);
    await tester.pump();
    expect((riddle.heard, riddle.isRight), (sentence, true));
    riddle.found(Team.blue);
    expect(riddle.over, isTrue);
    expect(riddle.scores[Team.blue], 3);
    await tester.pump();
  });

  testWidgets('the players judge what the phone did not get', (tester) async {
    final riddle = hearing([null, null, null])..start();
    await tester.pump();
    riddle.buzz(Team.blue);
    await tester.pump();
    riddle.reveal();
    riddle.found(Team.blue);
    expect(riddle.scores[Team.blue], 3);

    riddle.start();
    riddle.buzz(Team.red);
    await tester.pump();
    riddle.reveal();
    riddle.miss();
    expect(riddle.over, isTrue);
    expect(riddle.scores[Team.red], 0);
    await tester.pump();
  });

  test('each riddle has three clues that do not give the answer', () {
    for (final SecretWord(word: answer, forbidden: clues) in riddleBank) {
      expect(clues, hasLength(3), reason: answer);
      final word = answer.split(RegExp("[ ']")).last.toLowerCase();
      for (final clue in clues) {
        expect(clue.toLowerCase(), isNot(contains(word)), reason: answer);
      }
    }
  });
}
