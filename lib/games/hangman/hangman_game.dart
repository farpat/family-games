import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../words/secret_word.dart';
import '../team.dart';
import '../turns/word_banks.dart';

enum HangmanPhase {
  /// The team calls letters.
  playing,

  /// Every letter is found, or the team said the word.
  won,

  /// The man is hanged.
  lost,
}

/// Words of the drawing and mimes banks that make a good hangman: things,
/// not expressions nor actions.
/// Proper nouns of these themes: not fair in a hangman.
const hangmanProperNouns = {'Tour Eiffel'};

/// The theme is shown: without it, the first letters are pure luck.
final List<SecretWord> hangmanWords = {
  for (final bank in [drawingWords, mimeWords])
    for (final MapEntry(key: theme, value: words) in bank.entries)
      if (const {
        'Animal',
        'Objet',
        'Métier',
        'Sport',
        'Nourriture',
        'Lieu',
        'Véhicule',
        'Nature',
      }.contains(theme))
        for (final word in words)
          // Œ is two letters: no fair way to call it.
          if (!word.contains(RegExp('[œŒæÆ]')) &&
              !hangmanProperNouns.contains(word))
            word: SecretWord(theme, word),
}.values.toList();

/// The letter a key gives for a letter of the word: no accent, upper case.
/// Null when the character is not a letter (space, hyphen, apostrophe).
String? baseLetter(String char) {
  const accents = {
    'À': 'A', 'Â': 'A', 'Ä': 'A', //
    'É': 'E', 'È': 'E', 'Ê': 'E', 'Ë': 'E',
    'Î': 'I', 'Ï': 'I',
    'Ô': 'O', 'Ö': 'O',
    'Ù': 'U', 'Û': 'U', 'Ü': 'U',
    'Ÿ': 'Y',
    'Ç': 'C',
  };
  final upper = char.toUpperCase();
  final letter = accents[upper] ?? upper;
  return RegExp('^[A-Z]\$').hasMatch(letter) ? letter : null;
}

/// State of a hangman game: the teams take turns, one word each.
class HangmanGame extends ChangeNotifier {
  HangmanGame({List<SecretWord>? words, this.freshWord, Random? random})
    : words = words ?? hangmanWords,
      _random = random ?? Random() {
    _drawWord();
  }

  /// Wrong letters before the man is hanged: one stroke of the drawing each.
  static const maxErrors = 8;

  final List<SecretWord> words;

  /// A new word of the AI. [words] are used when there is none.
  final SecretWord? Function()? freshWord;
  final Random _random;
  final Map<Team, int> _scores = {for (final team in Team.values) team: 0};
  final Set<String> _usedWords = {};

  Team team = Team.blue;
  HangmanPhase phase = HangmanPhase.playing;
  String word = '';
  String theme = '';

  /// Letters called for this word, without accents.
  final Set<String> called = {};

  /// True when the team said the word instead of calling its last letters.
  bool _said = false;

  int get errors => called.where((letter) => !isInWord(letter)).length;

  int scoreOf(Team team) => _scores[team]!;

  /// True once a team has a point: leaving would lose something.
  bool get hasScore => _scores.values.any((score) => score > 0);

  void addPoint(Team team) {
    _scores[team] = _scores[team]! + 1;
    notifyListeners();
  }

  void removePoint(Team team) {
    if (_scores[team] == 0) return;
    _scores[team] = _scores[team]! - 1;
    notifyListeners();
  }

  /// The word as the TV shows it: found letters, a blank for the others.
  /// Spaces, hyphens and apostrophes show from the start.
  List<String?> get shown => [
    for (final char in word.split(''))
      switch (baseLetter(char)) {
        null => char,
        final letter
            when called.contains(letter) || phase != HangmanPhase.playing =>
          char.toUpperCase(),
        _ => null,
      },
  ];

  bool isInWord(String letter) =>
      word.split('').any((char) => baseLetter(char) == letter);

  /// The team calls a letter.
  void call(String letter) {
    if (phase != HangmanPhase.playing || !called.add(letter)) return;
    if (!isInWord(letter)) {
      if (errors >= maxErrors) phase = HangmanPhase.lost;
    } else if (word.split('').every((char) {
      final base = baseLetter(char);
      return base == null || called.contains(base);
    })) {
      _win();
    }
    notifyListeners();
  }

  /// The team said the whole word out loud.
  void sayWord() {
    if (phase != HangmanPhase.playing) return;
    _said = true;
    _win();
    notifyListeners();
  }

  bool get canUndo => _said || called.isNotEmpty;

  /// Takes back the last tap on this word, with its point or its error.
  void undo() {
    if (!canUndo) return;
    if (phase == HangmanPhase.won) _scores[team] = _scores[team]! - 1;
    phase = HangmanPhase.playing;
    if (_said) {
      _said = false;
    } else {
      called.remove(called.last);
    }
    notifyListeners();
  }

  void _win() {
    phase = HangmanPhase.won;
    _scores[team] = _scores[team]! + 1;
  }

  /// The other team gets a new word.
  void nextWord() {
    if (phase == HangmanPhase.playing) return;
    team = team.other;
    _drawWord();
    notifyListeners();
  }

  /// A word of the AI, or a random word of the bank not played yet in this
  /// game. Once every word was played,
  /// they all come back.
  void _drawWord() {
    var fresh = freshWord?.call();
    while (fresh != null && _usedWords.contains(fresh.word)) {
      fresh = freshWord?.call();
    }
    final secret = fresh ?? _bankWord();
    word = secret.word;
    theme = secret.theme;
    _usedWords.add(word);
    called.clear();
    _said = false;
    phase = HangmanPhase.playing;
  }

  SecretWord _bankWord() {
    var left = words
        .where((secret) => !_usedWords.contains(secret.word))
        .toList();
    if (left.isEmpty) {
      _usedWords.clear();
      left = words;
    }
    return left[_random.nextInt(left.length)];
  }
}
