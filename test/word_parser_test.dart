import 'dart:convert';

import 'package:family_games/words/word_kind.dart';
import 'package:family_games/words/word_parser.dart';
import 'package:flutter_test/flutter_test.dart';

String answer(String word, [List<String> forbidden = const []]) => jsonEncode({
  'cards': [
    {'theme': 'Objet', 'word': word, 'forbidden': forbidden},
  ],
});

void main() {
  const five = ['Vent', 'Ciel', 'Corde', 'Papier', 'Voler'];

  for (final (kind, word, forbidden, expected) in [
    (
      WordKind.mime,
      'faire d’une pierre deux coups',
      <String>[],
      "Faire d'une pierre deux coups",
    ),
    (WordKind.hangman, 'Sous‑marin', <String>[], 'Sous-marin'),
    (WordKind.forbidden, 'Cerf‑volant', five, 'Cerf-volant'),
  ]) {
    test('keeps $expected for ${kind.name}', () {
      expect(parseWords(kind, answer(word, forbidden)).single.word, expected);
    });
  }

  for (final (reason, kind, word, forbidden) in [
    ('an empty word', WordKind.mime, ' ', <String>[]),
    ('a letter with no key', WordKind.hangman, 'Œillet', <String>[]),
    ('a digit', WordKind.hangman, 'Boeing 747', <String>[]),
    (
      'a word too long for the blanks',
      WordKind.hangman,
      'Anticonstitutionnel',
      <String>[],
    ),
    ('too few forbidden words', WordKind.forbidden, 'Ski', ['Neige']),
    (
      'a forbidden word that holds the word',
      WordKind.forbidden,
      'Ski',
      ['Neige', 'Piste', 'Hiver', 'Bâtons', 'Skieur'],
    ),
  ]) {
    test('refuses $reason', () {
      expect(parseWords(kind, answer(word, forbidden)), isEmpty);
    });
  }
}
