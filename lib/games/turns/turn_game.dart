import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../words/secret_word.dart';
import '../team.dart';
import 'word_banks.dart';

enum TurnPhase {
  /// The team gets ready: one player takes the tablet.
  ready,

  /// The player reads the secret word, hidden from the TV.
  secret,

  /// The player mimes or draws, the team guesses against the clock.
  playing,

  /// The word was found or the time is over.
  result,
}

/// State of a turn game (mimes, drawing): teams take turns, one word each.
class TurnGame extends ChangeNotifier {
  TurnGame({
    required this.bank,
    this.turnSeconds = 60,
    this.chainWords = false,
    this.freshWord,
    Random? random,
  }) : _random = random ?? Random();

  /// True when a turn goes on until the time is over: each found or passed
  /// word gives a new one (Tabou). Otherwise a found word ends the turn.
  final bool chainWords;

  /// Words found in the current turn.
  int foundThisTurn = 0;

  /// Forbidden words said in the current turn.
  int foulsThisTurn = 0;

  final WordBank bank;

  /// A new word of the AI. The bank is used when there is none.
  final SecretWord? Function()? freshWord;
  final Random _random;
  final Map<Team, int> _scores = {for (final team in Team.values) team: 0};
  final Set<String> _usedWords = {};

  TurnPhase phase = TurnPhase.ready;
  Team team = Team.blue;

  /// Turns over so far: the scores show from the second turn.
  int turnsPlayed = 0;
  String theme = '';
  String word = '';

  /// Forbidden words that come with a word of the AI.
  List<String> forbidden = const [];

  /// True when the last word was found before the end of the time.
  bool found = false;

  /// Time of a turn, chosen on the setup screen.
  final int turnSeconds;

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

  /// The player takes the tablet and sees a word.
  void reveal() {
    if (phase != TurnPhase.ready) return;
    _drawWord();
    phase = TurnPhase.secret;
    notifyListeners();
  }

  /// Another word, when the player does not like this one.
  void changeWord() {
    if (phase != TurnPhase.secret) return;
    _drawWord();
    notifyListeners();
  }

  /// The word is hidden and the clock starts.
  void start() {
    if (phase != TurnPhase.secret) return;
    foundThisTurn = 0;
    foulsThisTurn = 0;
    phase = TurnPhase.playing;
    notifyListeners();
  }

  /// The team found the word: it scores.
  void foundWord() {
    if (phase != TurnPhase.playing) return;
    _scores[team] = _scores[team]! + 1;
    foundThisTurn++;
    if (chainWords) {
      _drawWord();
    } else {
      found = true;
      phase = TurnPhase.result;
    }
    notifyListeners();
  }

  /// The player gives up this word and takes another one, with no point.
  void passWord() {
    if (phase != TurnPhase.playing || !chainWords) return;
    _drawWord();
    notifyListeners();
  }

  /// The player said a forbidden word: the other team scores.
  void sayForbidden() {
    if (phase != TurnPhase.playing || !chainWords) return;
    _scores[team.other] = _scores[team.other]! + 1;
    foulsThisTurn++;
    _drawWord();
    notifyListeners();
  }

  void timeUp() {
    if (phase != TurnPhase.playing) return;
    found = chainWords && foundThisTurn > 0;
    phase = TurnPhase.result;
    notifyListeners();
  }

  /// The other team plays.
  void nextTurn() {
    if (phase != TurnPhase.result) return;
    team = team.other;
    turnsPlayed++;
    phase = TurnPhase.ready;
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
    if (fresh != null) {
      theme = fresh.theme;
      word = fresh.word;
      forbidden = fresh.forbidden;
      _usedWords.add(fresh.word);
      return;
    }
    forbidden = const [];
    final all = [
      for (final entry in bank.entries)
        for (final word in entry.value) (entry.key, word),
    ];
    var left = all.where((pair) => !_usedWords.contains(pair.$2)).toList();
    if (left.isEmpty) {
      _usedWords.clear();
      left = all;
    }
    final (nextTheme, nextWord) = left[_random.nextInt(left.length)];
    theme = nextTheme;
    word = nextWord;
    _usedWords.add(nextWord);
  }
}
