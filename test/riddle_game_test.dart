import 'dart:async';

import 'package:family_games/games/riddle/riddle_game.dart';
import 'package:family_games/games/team.dart';
import 'package:family_games/games/riddle/riddles.dart';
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

  test('each riddle has three clues that do not give the answer', () {
    for (final MapEntry(key: answer, value: clues) in riddleBank) {
      expect(clues, hasLength(3), reason: answer);
      final word = answer.split(RegExp("[ ']")).last.toLowerCase();
      for (final clue in clues) {
        expect(clue.toLowerCase(), isNot(contains(word)), reason: answer);
      }
    }
  });
}
