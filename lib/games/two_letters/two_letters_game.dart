import 'dart:math';

import 'package:flutter/foundation.dart';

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
  TwoLettersGame({Random? random}) : _random = random ?? Random() {
    _nextRound();
  }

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
    buzzedTeam = null;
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
    buzzedTeam = null;
    round++;
  }
}
