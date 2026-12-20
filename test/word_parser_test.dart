import 'dart:convert';

import 'package:family_games/words/word_kind.dart';
import 'package:family_games/words/word_parser.dart';
import 'package:flutter_test/flutter_test.dart';

String answer(
  String word, [
  List<String> forbidden = const [],
  String theme = 'Objet',
]) => jsonEncode({
  'cards': [
    {'theme': theme, 'word': word, 'forbidden': forbidden},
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
    (WordKind.oneWord, 'arc‑en‑ciel', <String>[], 'Arc-en-ciel'),
  ]) {
    test('keeps $expected for ${kind.name}', () {
      expect(
        parseWords(
          kind,
          answer(word, forbidden, kind.themes.first),
        ).single.word,
        expected,
      );
    });
  }

  test('drops a card of a theme taken out of the game', () {
    expect(
      parseWords(WordKind.mime, answer('Louis XIV', [], 'Personnage célèbre')),
      isEmpty,
    );
  });

  test('keeps the three clues of a riddle, without final point', () {
    final card = parseWords(
      WordKind.riddle,
      answer('Le guépard', [
        'Je ne sais pas rugir.',
        'Mes taches sont pleines',
        'Je cours plus vite que tous',
      ], 'Animal'),
    ).single;
    expect(card.forbidden, [
      'Je ne sais pas rugir',
      'Mes taches sont pleines',
      'Je cours plus vite que tous',
    ]);
  });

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
    ('more than one word', WordKind.oneWord, 'Brosse à dents', <String>[]),
    ('a riddle with two clues', WordKind.riddle, 'Mars', ['Rouge', 'Lunes']),
    (
      'a riddle clue that says the answer',
      WordKind.riddle,
      'Le Titanic',
      ['Je suis un paquebot', 'Je date de 1912', 'Le Titanic a coulé'],
    ),
  ]) {
    test('refuses $reason', () {
      expect(parseWords(kind, answer(word, forbidden)), isEmpty);
    });
  }
}
