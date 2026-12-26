import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../words/played_cards.dart';
import '../../words/secret_word.dart';
import '../riddle/answer_match.dart';
import '../team.dart';
import 'one_word_words.dart';

enum OneWordPhase {
  /// The phone shows the word to the player who gives the clues.
  deal,

  /// The player gives one clue after the other to their team.
  clue,

  /// The word is found, or the clues are spent.
  result,
}

/// The teams play one word each in turn. One player knows the word and
/// gives their team one word at a time, 5 clues at most: the first clue is
/// worth the most, then one point less at each clue.
class OneWordGame extends ChangeNotifier {
  OneWordGame({
    this.listen = _deaf,
    this.freshWord,
    PlayedCards? played,
    Random? random,
  }) : _played = played ?? PlayedCards(),
       _random = random ?? Random();

  /// Points of the first clue.
  static const firstPoints = 5;

  /// A team with these points wins, once both teams played as many words.
  static const goal = 20;

  static Future<List<String>?> _deaf() async => null;

  /// What the phone heard, best guess first. Null: nothing.
  final Future<List<String>?> Function() listen;

  /// A new word of the AI. Null: the bank.
  final SecretWord? Function()? freshWord;

  final Random _random;

  /// The cards already played, this evening or before.
  final PlayedCards _played;

  final Map<Team, int> scores = {for (final team in Team.values) team: 0};

  OneWordPhase phase = OneWordPhase.deal;
  String word = '';

  /// The team that plays this word.
  Team turn = Team.blue;

  /// What the team wins if it finds now.
  int points = firstPoints;

  /// Words played since the game started.
  int _words = 0;

  /// True while the phone listens to the answer.
  bool listening = false;

  /// True when the phone heard nothing: the players judge.
  bool unheard = false;

  /// The last wrong answer heard by the phone, for the screen.
  String? wrongGuess;

  /// Wrong answers, for the screen to play a sound.
  int wrongs = 0;

  /// The team that found the word, null when it did not.
  Team? scorer;

  /// Changes at each new clue: a late answer of the phone is forgotten.
  int _clue = 0;

  /// The team that has won the game, null while it goes on.
  Team? get winner {
    // Both teams had as many words: a tie plays on.
    if (_words.isOdd || scores[Team.blue] == scores[Team.red]) return null;
    final best = scores[Team.blue]! > scores[Team.red]! ? Team.blue : Team.red;
    return scores[best]! >= goal ? best : null;
  }

  /// A new word, shown first to the player who gives the clues.
  void start() {
    final SecretWord card =
        freshWord?.call() ??
        _played.draw(oneWordBank, nameOf: (card) => card.word, random: _random);
    word = card.word;
    _played.add(word);
    points = firstPoints;
    scorer = null;
    phase = OneWordPhase.deal;
    _newClue();
    notifyListeners();
  }

  /// The player has seen the word: the first clue.
  void play() {
    if (phase != OneWordPhase.deal) return;
    phase = OneWordPhase.clue;
    notifyListeners();
  }

  /// The clue had the word or a word of its family: the word is lost.
  void forbidden() {
    if (phase != OneWordPhase.clue) return;
    _end();
  }

  /// The team says its answer: the phone listens.
  Future<void> hear() async {
    if (phase != OneWordPhase.clue || listening) return;
    final clue = _clue;
    listening = true;
    unheard = false;
    wrongGuess = null;
    notifyListeners();
    final sentences = await listen();
    if (clue != _clue) return;
    listening = false;
    if (sentences != null && saysAnswer(word, sentences)) return _found();
    final guess = sentences?.firstOrNull ?? '';
    if (guess.isEmpty) {
      unheard = true;
      return notifyListeners();
    }
    wrongs++;
    _pass(guess: guess);
  }

  /// The players judge what the phone did not hear.
  void judge({required bool right}) {
    if (phase != OneWordPhase.clue || listening) return;
    right ? _found() : _pass();
  }

  /// The next word, for the other team.
  void next() {
    if (phase != OneWordPhase.result) return;
    if (winner != null) {
      for (final team in Team.values) {
        scores[team] = 0;
      }
      _words = 0;
    }
    turn = turn.other;
    start();
  }

  void _found() {
    scores[turn] = scores[turn]! + points;
    scorer = turn;
    _end();
  }

  /// The clue is spent: one point less for the next one.
  void _pass({String? guess}) {
    points--;
    _newClue();
    wrongGuess = guess;
    if (points == 0) return _end();
    notifyListeners();
  }

  void _end() {
    _words++;
    _newClue();
    phase = OneWordPhase.result;
    notifyListeners();
  }

  void _newClue() {
    _clue++;
    listening = false;
    unheard = false;
    wrongGuess = null;
  }

  @override
  void dispose() {
    _clue++;
    super.dispose();
  }
}
