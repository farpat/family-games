import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../words/secret_word.dart';
import '../riddle/answer_match.dart';
import '../team.dart';
import 'one_word_words.dart';

enum OneWordPhase {
  /// The phone shows the word to one player of each team.
  deal,

  /// The teams give their clues in turn.
  clue,

  /// The word is found, or nobody found it.
  result,
}

/// One player of each team knows the word. In turn, each gives one word to
/// their partner: the first clue is worth the most, then one point less at
/// each clue. The first partner who finds scores for their team.
class OneWordGame extends ChangeNotifier {
  OneWordGame({this.listen = _deaf, this.freshWord, Random? random})
    : _random = random ?? Random();

  /// Points of the first clue.
  static const firstPoints = 5;

  /// The first team with these points wins.
  static const goal = 20;

  static Future<List<String>?> _deaf() async => null;

  /// What the phone heard, best guess first. Null: nothing.
  final Future<List<String>?> Function() listen;

  /// A new word of the AI. Null: the bank.
  final SecretWord? Function()? freshWord;

  final Random _random;
  final List<SecretWord> _deck = [];

  final Map<Team, int> scores = {for (final team in Team.values) team: 0};

  OneWordPhase phase = OneWordPhase.deal;
  String word = '';

  /// The team that gives the first clue of this word.
  Team starter = Team.blue;

  /// The team whose partner answers now.
  Team turn = Team.blue;

  /// What a team wins if its partner finds now.
  int points = firstPoints;

  /// True while the phone listens to the answer.
  bool listening = false;

  /// True when the phone heard nothing: the players judge.
  bool unheard = false;

  /// The last wrong answer heard by the phone, for the screen.
  String? wrongGuess;

  /// Wrong answers, for the screen to play a sound.
  int wrongs = 0;

  /// The team that found the word, null when nobody did.
  Team? scorer;

  /// Changes at each new clue: a late answer of the phone is forgotten.
  int _clue = 0;

  /// The team that has won the game, null while it goes on.
  Team? get winner {
    for (final team in Team.values) {
      if (scores[team]! >= goal) return team;
    }
    return null;
  }

  /// A new word, shown first to the players who give the clues.
  void start() {
    // No word of the bank comes back before all the others.
    if (_deck.isEmpty) _deck.addAll([...oneWordBank]..shuffle(_random));
    word = (freshWord?.call() ?? _deck.removeLast()).word;
    turn = starter;
    points = firstPoints;
    scorer = null;
    phase = OneWordPhase.deal;
    _newClue();
    notifyListeners();
  }

  /// Both players have seen the word: the first clue.
  void play() {
    if (phase != OneWordPhase.deal) return;
    phase = OneWordPhase.clue;
    notifyListeners();
  }

  /// The clue had the word or a word of its family: the hand passes.
  void forbidden() {
    if (phase != OneWordPhase.clue) return;
    _pass();
  }

  /// The partner says their answer: the phone listens.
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

  /// The next word: the other team gives the first clue.
  void next() {
    if (phase != OneWordPhase.result) return;
    if (winner != null) {
      for (final team in Team.values) {
        scores[team] = 0;
      }
    }
    starter = starter.other;
    start();
  }

  void _found() {
    scores[turn] = scores[turn]! + points;
    scorer = turn;
    _end();
  }

  /// The clue is spent: one point less, and the other team's turn.
  void _pass({String? guess}) {
    points--;
    _newClue();
    wrongGuess = guess;
    if (points == 0) return _end();
    turn = turn.other;
    notifyListeners();
  }

  void _end() {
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
