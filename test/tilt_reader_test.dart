import 'package:family_games/games/forehead/forehead_pages.dart';
import 'package:family_games/games/forehead/tilt_reader.dart';
import 'package:flutter_test/flutter_test.dart';

/// The moves read while the phone keeps each position for half a second.
List<TiltMove> movesOf(List<double> positions) {
  final reader = TiltReader();
  return [
    for (final position in positions)
      for (var i = 0; i < 25; i++) ?reader.read(position),
  ];
}

void main() {
  for (final (name, positions, moves) in [
    ('screen down is found', [0.0, -9.0], [TiltMove.found]),
    ('screen up is passed', [0.0, 9.0], [TiltMove.passed]),
    ('a small tilt is nothing', [0.0, 5.0, -5.0], <TiltMove>[]),
    ('a phone taken from a table is nothing', [9.8, 0.0], <TiltMove>[]),
    (
      'one tilt is one word until the phone stands up',
      [0.0, -9.0, -5.0, -9.0, 0.0, -9.0],
      [TiltMove.found, TiltMove.found],
    ),
    (
      'down then up without a stop is one word',
      [0.0, -9.0, 0.0, 9.0],
      [TiltMove.found, TiltMove.passed],
    ),
  ]) {
    test(name, () => expect(movesOf(positions), moves));
  }

  test('a short shake is nothing', () {
    final reader = TiltReader();
    for (final value in [0.0, 0.0, -15.0, 0.0, 0.0, 15.0, 0.0]) {
      expect(reader.read(value), isNull);
    }
  });

  for (final (word, lines) in [
    ('Girafe', 'Girafe'),
    ('Le Père Noël', 'Le Père\nNoël'),
    ('Le Petit Chaperon rouge', 'Le Petit\nChaperon rouge'),
    ('Trottinette', 'Trottinette'),
  ]) {
    test('"$word" is cut to be bigger', () => expect(inTwoLines(word), lines));
  }
}
