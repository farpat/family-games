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
    (
      WordKind.actionOrTruth,
      'imite une poule qui traverse la route pendant 10 secondes.',
      <String>[],
      'Imite une poule qui traverse la route pendant 10 secondes',
    ),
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

  for (final (theme, text, kept) in [
    ('Vérité à 1', "Qu'as-tu fait récemment en cachette ?", 1),
    ('Vérité à 1', 'Quel est ton vrai point faible ?', 1),
    ('Vérité à 1', 'Que ferais-tu avec des cheveux arc-en-ciel ?', 0),
    ('Vérité à 1', 'Que fais-tu si tu perds ?', 0),
    ('Vérité à 2', 'Préférez-vous la mer ou la montagne ?', 0),
    ('Vérité à 3', 'Qui de vous trois rit le plus fort ?', 1),
    ('Vérité à 2', 'Quel est votre meilleur souvenir ?', 0),
    ('Action à 1', 'Fais 10 pompes', 1),
    ('Vérité à 2', 'Qui de vous deux a déjà triché à un jeu ?', 0),
    ('Action à 3', 'Faites 15 secondes de la table sans bouger', 0),
    ('Vérité à 3', 'Qui de vous trois a le plus de peurs rigolotes ?', 0),
    ('Action à 1', 'Fais le poirier contre un mur pendant 20 secondes', 1),
    ('Action à 1', 'Fais le poirier pendant 20 secondes', 0),
    ('Action à 1', 'Saute comme un kangourou', 0),
    ('Action à 3', 'Formez une pyramide humaine pendant 10 secondes', 0),
    ('Action à 2', "L'un raconte 3 gestes, l'autre les imite", 0),
    ('Vérité à 1', 'Imite une poule', 0),
    ('Action à 1', 'Quel est ton plat préféré ?', 0),
  ]) {
    test('keeps $kept card for "$text" as $theme', () {
      final cards = parseWords(WordKind.actionOrTruth, answer(text, [], theme));
      expect(cards, hasLength(kept));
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
