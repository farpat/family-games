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

  test('no word to explain comes in two themes', () {
    final words = [for (final cards in forbiddenBank.values) ...cards.keys];
    final seen = <String>{};
    final twice = [
      for (final word in words)
        if (!seen.add(word.toLowerCase())) word,
    ];
    expect(twice, isEmpty);
    expect(words.length, greaterThan(800));
  });

  test('no forbidden word gives the word away', () {
    final giveaways = [
      for (final cards in forbiddenBank.values)
        for (final MapEntry(key: word, value: forbidden) in cards.entries)
          for (final banned in forbidden)
            // Saying it already says the word: a useless ban.
            if (banned.toLowerCase().contains(word.toLowerCase()))
              '$word: $banned',
    ];
    expect(giveaways, isEmpty);
  });

  test('the game keeps the first forbidden words, the most obvious', () {
    expect(forbiddenFor('Animal', 'Girafe', count: 3), [
      'Cou',
      'Long',
      'Afrique',
    ]);
  });
}
