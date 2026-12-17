import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../words/secret_word.dart';
import '../team.dart';
import 'goose_cards.dart';

enum GoosePhase {
  /// The team can roll the die.
  ready,

  /// The pawn walks, one square at a time.
  moving,

  /// On a card square: action or truth.
  choosing,

  /// The team plays its card, the other team judges.
  challenge,

  /// A pawn is on the last square.
  won,
}

enum Square { start, plain, card, goose, well, finish }

/// What just happened, told above the board.
enum GooseNews { none, success, failure, goose, well }

/// State of a goose game: a race between two pawns, one for each team.
class GooseGame extends ChangeNotifier {
  GooseGame({
    this.squares = 40,
    this.teamSize = 3,
    this.freshCard,
    Random? random,
  }) : _random = random ?? Random();

  /// Squares of the board, with the start and the finish.
  final int squares;

  /// The biggest group a card can ask for.
  final int teamSize;

  /// A new card of the AI for one of these themes. The bank is used when
  /// there is none.
  final SecretWord? Function(Set<String> themes)? freshCard;
  final Random _random;

  final Map<Team, int> _positions = {for (final team in Team.values) team: 0};
  final Set<Team> _inWell = {};
  final Set<String> _played = {};
  int _stepsLeft = 0;

  Team team = Team.blue;
  GoosePhase phase = GoosePhase.ready;
  int die = 1;
  Challenge? challenge;

  /// The team takes another card once a turn, for a card that does not suit.
  bool canChangeCard = false;
  GooseNews news = GooseNews.none;

  /// Squares lost with the last failed card.
  int lost = 0;

  /// The team the news is about.
  Team newsTeam = Team.blue;

  /// The team in the well that has just missed its turn.
  Team? skipped;

  int positionOf(Team team) => _positions[team]!;

  bool get hasMoved => _positions.values.any((position) => position > 0);

  /// Half of the squares have a card.
  Square squareAt(int index) => switch (index) {
    0 => Square.start,
    _ when index == squares - 1 => Square.finish,
    _ when index.isOdd => Square.card,
    _ when index % 12 == 6 => Square.goose,
    _ when index % 12 == 10 => Square.well,
    _ => Square.plain,
  };

  /// The board has three parts, each one harder: 1, 2 then 3.
  int levelAt(int index) => min(2, index * 3 ~/ squares) + 1;

  void roll() {
    if (phase != GoosePhase.ready) return;
    die = _random.nextInt(6) + 1;
    _stepsLeft = die;
    phase = GoosePhase.moving;
    news = GooseNews.none;
    skipped = null;
    notifyListeners();
  }

  /// One square forward. The last step plays the square.
  void step() {
    if (phase != GoosePhase.moving) return;
    final position = _positions[team]! + 1;
    _positions[team] = position;
    _stepsLeft--;
    // No exact number needed at the end: the game stays short.
    if (position == squares - 1) {
      phase = GoosePhase.won;
    } else if (_stepsLeft == 0) {
      switch (squareAt(position)) {
        case Square.card:
          phase = GoosePhase.choosing;
        case Square.goose:
          _tell(GooseNews.goose);
          phase = GoosePhase.ready;
        case Square.well:
          _tell(GooseNews.well);
          _inWell.add(team);
          _endTurn();
        case Square.start || Square.plain || Square.finish:
          _endTurn();
      }
    }
    notifyListeners();
  }

  void choose(ChallengeKind kind) {
    if (phase != GoosePhase.choosing) return;
    _deal(kind);
    canChangeCard = true;
    phase = GoosePhase.challenge;
    notifyListeners();
  }

  /// Another card of the same kind.
  void changeCard() {
    if (phase != GoosePhase.challenge || !canChangeCard) return;
    _deal(challenge!.kind);
    canChangeCard = false;
    notifyListeners();
  }

  void _deal(ChallengeKind kind) {
    final card = _draw(kind);
    _played.add(card.text);
    challenge = card.atLevel(levelAt(_positions[team]!));
  }

  /// The other team says if the card is done.
  void judge({required bool success}) {
    if (phase != GoosePhase.challenge) return;
    if (!success) {
      // The square behind is not played: no chain of bad luck.
      lost = challenge!.penalty;
      _positions[team] = max(0, _positions[team]! - lost);
    }
    _tell(success ? GooseNews.success : GooseNews.failure);
    challenge = null;
    _endTurn();
    notifyListeners();
  }

  /// A new race. The team that lost starts.
  void restart() {
    if (phase != GoosePhase.won) return;
    for (final team in Team.values) {
      _positions[team] = 0;
    }
    _inWell.clear();
    team = team.other;
    news = GooseNews.none;
    skipped = null;
    phase = GoosePhase.ready;
    notifyListeners();
  }

  void _tell(GooseNews value) {
    news = value;
    newsTeam = team;
  }

  void _endTurn() {
    phase = GoosePhase.ready;
    final next = team.other;
    if (_inWell.contains(next)) {
      _inWell.remove(next);
      // Both in the well: each one misses a turn, so the other plays.
      if (!_inWell.remove(team)) {
        skipped = next;
        return;
      }
    }
    team = next;
  }

  Challenge _draw(ChallengeKind kind) {
    final take = freshCard;
    if (take != null) {
      final themes = kind.themesUpTo(teamSize);
      var card = take(themes);
      while (card != null && _played.contains(card.word)) {
        card = take(themes);
      }
      if (card != null) return Challenge.fromWord(kind, card);
    }
    final players = _random.nextInt(teamSize) + 1;
    final cards = challengeBank[kind.themeFor(players)]!;
    var left = cards.where((text) => !_played.contains(text)).toList();
    if (left.isEmpty) {
      _played.removeAll(cards);
      left = cards;
    }
    return Challenge(kind, players, left[_random.nextInt(left.length)]);
  }
}
