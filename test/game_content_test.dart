import 'package:family_games/games/forbidden/forbidden_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every word to explain has 5 different forbidden words', () {
    for (final theme in forbiddenBank.keys) {
      for (final MapEntry(key: word, value: forbidden)
          in forbiddenBank[theme]!.entries) {
        expect(forbidden.toSet(), hasLength(5), reason: word);
        expect(forbidden, isNot(contains(word)), reason: word);
      }
    }
  });

  test('the game keeps the first forbidden words, the most obvious', () {
    expect(forbiddenFor('Animal', 'Girafe', count: 3), [
      'Cou',
      'Long',
      'Afrique',
    ]);
  });
}
