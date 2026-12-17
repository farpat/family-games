import 'dart:async';

import 'package:family_games/games/car/car_content.dart';
import 'package:family_games/games/car/car_game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<String> said;

  CarGame game(CarMode mode) {
    final game = CarGame(
      mode: mode,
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

  for (final mode in CarMode.values) {
    testWidgets('${mode.name} goes to its end alone', (tester) async {
      final car = game(mode)..start();
      await tester.pump();
      final lines = car.lineCount;
      for (var i = 0; i < lines; i++) {
        expect(car.over, isFalse);
        expect(car.index, i);
        await tester.pump(mode.pause);
      }
      expect(car.over, isTrue);
      // Each line once, then the ending.
      expect(said, hasLength(lines + 1));
      expect(said.toSet(), hasLength(lines + 1));
      await tester.pump(const Duration(minutes: 5));
      expect(said, hasLength(lines + 1));
    });
  }

  testWidgets('a pause stops the clock and then says the line again', (
    tester,
  ) async {
    final car = game(CarMode.riddle)..start();
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    car.pause();
    await tester.pump(const Duration(minutes: 5));
    expect(car.index, 0);
    car.resume();
    await tester.pump();
    expect(said, hasLength(2));
    expect(said.first, said.last);
    await tester.pump(CarMode.riddle.pause);
    expect(car.index, 1);
  });

  testWidgets('the end of a skipped text does not start the clock', (
    tester,
  ) async {
    final voices = <Completer<bool>>[];
    final car = CarGame(
      mode: CarMode.yesNo,
      say: (_) {
        voices.add(Completer());
        return voices.last.future;
      },
      silence: () {},
    );
    addTearDown(car.dispose);
    car.start();
    await tester.pump(const Duration(minutes: 1));
    expect(car.index, 0, reason: 'the voice still speaks');
    car.skip();
    voices.first.complete(true);
    await tester.pump(const Duration(minutes: 1));
    expect(car.index, 1);
    voices.last.complete(true);
    await tester.pump();
    await tester.pump(CarMode.yesNo.pause);
    expect(car.index, 2);
  });

  testWidgets('a found riddle gives the answer', (tester) async {
    final car = game(CarMode.riddle)..start();
    car.stop();
    await tester.pump();
    expect(car.over, isTrue);
    expect(said.last, startsWith('Bravo'));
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

  test('nothing in the bank is written twice', () {
    for (final bank in [yesNoQuestions, storyStarts, storySurprises]) {
      expect(bank.toSet(), hasLength(bank.length));
    }
  });
}
