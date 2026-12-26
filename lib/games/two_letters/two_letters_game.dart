import 'dart:math';

import 'package:flutter/foundation.dart';

import '../hangman/hangman_game.dart' show baseLetter;
import '../team.dart';

const themes = [
  'Prénom masculin',
  'Prénom féminin',
  'Partie du corps',
  'Animal',
  'Fruit ou légume',
  'Végétal',
  'Pays',
  'Métier',
  'Objet',
  'Marque',
  'Sport',
  'Ville de France',
];

/// Letters that appear often in French words, so most rounds have answers.
const letters = 'ABCDEFGILMNOPRSTU';

/// State of a "Deux lettres" game: the current round and the scores.
class TwoLettersGame extends ChangeNotifier {
  TwoLettersGame({
    Random? random,
    this.listen = _deaf,
    this.judgeTheme = _unsure,
  }) : _random = random ?? Random() {
    _nextRound();
  }

  static Future<List<String>?> _deaf() async => null;

  /// What the phone heard after a buzz, best guess first. Null: nothing.
  final Future<List<String>?> Function() listen;

  static Future<bool?> _unsure(String theme, String word) async => null;

  /// Says if a word goes with a theme. Null: nobody knows but the players.
  final Future<bool?> Function(String theme, String word) judgeTheme;

  /// True while the phone listens to the word of the team that buzzed.
  bool listening = false;

  /// The word the phone heard, for everyone to see. Null: nothing heard.
  String? heard;

  /// True when the heard word goes with the theme, null when it is not known.
  bool? _fitsTheme;

  /// What the phone thinks of the heard word, null when it does not know.
  /// The players have the last word.
  bool? get isRight => switch (heard) {
    null => null,
    final word when !hasLetters(word) => false,
    _ => _fitsTheme,
  };

  /// True when the heard word has this letter: its tile lights up.
  bool isHeard(String letter) => _lettersOf(heard ?? '').contains(letter);

  /// True when the phone listened and heard nothing.
  bool unheard = false;

  /// Changes at each buzz: a late answer of the phone is not shown.
  int _hearing = 0;

  final Random _random;
  final Map<Team, int> _scores = {for (final team in Team.values) team: 0};

  String theme = '';
  String firstLetter = '';
  String secondLetter = '';
  int round = 0;

  /// The team that buzzed first in this round, or null.
  Team? buzzedTeam;

  int scoreOf(Team team) => _scores[team]!;

  /// True once a team has a point: leaving would lose something.
  bool get hasScore => _scores.values.any((score) => score > 0);

  /// Manual score fix, outside of a round.
  void addPoint(Team team) {
    _scores[team] = _scores[team]! + 1;
    notifyListeners();
  }

  void removePoint(Team team) {
    if (_scores[team] == 0) return;
    _scores[team] = _scores[team]! - 1;
    notifyListeners();
  }

  /// Skips the round: new theme, new letters.
  void skip() {
    _nextRound();
    notifyListeners();
  }

  /// Only the first team to buzz takes the hand.
  void buzz(Team team) {
    if (buzzedTeam != null) return;
    buzzedTeam = team;
    _hear();
  }

  /// True when [text] has both letters, accents left aside.
  bool hasLetters(String text) {
    final found = _lettersOf(text);
    return found.contains(firstLetter) && found.contains(secondLetter);
  }

  Set<String?> _lettersOf(String text) =>
      text.split('').map(baseLetter).toSet();

  /// The phone heard nothing: it listens again.
  void repeat() {
    if (buzzedTeam == null || listening) return;
    _hear();
  }

  Future<void> _hear() async {
    final hearing = ++_hearing;
    listening = true;
    unheard = false;
    heard = null;
    _fitsTheme = null;
    notifyListeners();
    final sentences = await listen();
    if (hearing != _hearing) return;
    listening = false;
    // The guess with both letters, if the phone has one.
    final guess =
        sentences?.where(hasLetters).firstOrNull ?? sentences?.firstOrNull;
    heard = (guess?.isEmpty ?? true) ? null : guess;
    unheard = heard == null;
    notifyListeners();
    if (guess == null || !hasLetters(guess)) return;
    final fits = await judgeTheme(theme, guess);
    if (hearing != _hearing) return;
    _fitsTheme = fits;
    notifyListeners();
  }

  /// The answer is right: the team scores and a new round starts.
  void accept() {
    final team = buzzedTeam;
    if (team == null) return;
    _scores[team] = _scores[team]! + 1;
    _nextRound();
    notifyListeners();
  }

  /// The answer is wrong or too late: both teams can buzz again.
  void reject() {
    if (buzzedTeam == null) return;
    _clearBuzz();
    notifyListeners();
  }

  void _nextRound() {
    var nextTheme = theme;
    while (nextTheme == theme) {
      nextTheme = themes[_random.nextInt(themes.length)];
    }
    theme = nextTheme;
    firstLetter = letters[_random.nextInt(letters.length)];
    do {
      secondLetter = letters[_random.nextInt(letters.length)];
    } while (secondLetter == firstLetter);
    _clearBuzz();
    round++;
  }

  @override
  void dispose() {
    _hearing++;
    super.dispose();
  }

  void _clearBuzz() {
    _hearing++;
    buzzedTeam = null;
    listening = false;
    unheard = false;
    heard = null;
    _fitsTheme = null;
  }
}
