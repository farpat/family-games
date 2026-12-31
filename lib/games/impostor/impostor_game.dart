import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../words/played_cards.dart';
import '../../words/secret_word.dart';
import 'impostor_words.dart';

enum ImpostorPhase {
  /// The phone goes round: each player reads their word.
  deal,

  /// Each player says one word about their own.
  talk,

  /// The group points at someone.
  vote,

  /// The group pointed at an innocent, and has another tour to find.
  wrong,
  result,
}

/// Everybody has the same word but one player, who must not be found.
/// In a tour each player says a word, then the group votes. A round has one
/// or more tours: a player pointed at by mistake is out until the next round.
class ImpostorGame extends ChangeNotifier {
  ImpostorGame({
    required this.names,
    required this.tours,
    this.freshPair,
    PlayedCards? played,
    Random? random,
  }) : _played = played ?? PlayedCards(),
       scores = List.filled(names.length, 0),
       _random = random ?? Random() {
    _draw();
  }

  static const fewestPlayers = 3;

  /// Before the first game; the last players are kept after that.
  static const usualPlayers = 4;
  static const mostPlayers = 10;
  static const mostTours = 3;

  /// The tours that make sense: each one puts a player out, and two players
  /// left cannot vote.
  static List<int> tourChoices(int players) => [
    for (var tours = 1; tours <= min(mostTours, players - 2); tours++) tours,
  ];

  /// The tours advised: alone against many, the impostor wins too easily.
  static int toursFor(int players) => switch (players) {
    <= 3 => 1,
    <= 5 => 2,
    _ => 3,
  };

  final List<String> names;
  final List<int> scores;

  /// How many times the group can vote in a round.
  final int tours;

  /// The current tour, from 1.
  int tour = 1;
  final Set<int> _out = {};

  /// Who still speaks and can be pointed at.
  List<int> get playersIn => [
    for (var i = 0; i < names.length; i++)
      if (!_out.contains(i)) i,
  ];

  /// A new pair of the AI. The bank is used when there is none.
  final SecretWord? Function()? freshPair;
  final Random _random;

  /// The cards already played, this evening or before.
  final PlayedCards _played;

  ImpostorPhase phase = ImpostorPhase.deal;
  late String word;

  /// The close word.
  late String decoy;
  late int impostor;

  /// Who speaks first.
  late int first;

  /// The player the group pointed at.
  int? accused;

  bool get caught => accused == impostor;

  /// What a player reads. The impostor gets the close word and does not know
  /// their role.
  String wordOf(int player) => player == impostor ? decoy : word;

  void endDeal() => _move(ImpostorPhase.deal, ImpostorPhase.talk);

  void vote() => _move(ImpostorPhase.talk, ImpostorPhase.vote);

  /// A draw: the players talk again.
  void talkAgain() => _move(ImpostorPhase.vote, ImpostorPhase.talk);

  void accuse(int player) {
    if (phase != ImpostorPhase.vote || _out.contains(player)) return;
    accused = player;
    if (caught) {
      for (var i = 0; i < names.length; i++) {
        if (i != impostor) scores[i]++;
      }
      return _move(ImpostorPhase.vote, ImpostorPhase.result);
    }
    if (tour < tours) {
      _out.add(player);
      return _move(ImpostorPhase.vote, ImpostorPhase.wrong);
    }
    scores[impostor] += 2;
    _move(ImpostorPhase.vote, ImpostorPhase.result);
  }

  void nextTour() {
    if (phase != ImpostorPhase.wrong) return;
    tour++;
    first = _drawFirst();
    _move(ImpostorPhase.wrong, ImpostorPhase.talk);
  }

  void nextRound() {
    if (phase != ImpostorPhase.result) return;
    _draw();
    _move(ImpostorPhase.result, ImpostorPhase.deal);
  }

  void _move(ImpostorPhase from, ImpostorPhase to) {
    if (phase != from) return;
    phase = to;
    notifyListeners();
  }

  void _draw() {
    final pair = _drawPair();
    // Either word can be the one of the group.
    final both = [pair.word, pair.forbidden.first]..shuffle(_random);
    word = both.first;
    decoy = both.last;
    impostor = _random.nextInt(names.length);
    tour = 1;
    _out.clear();
    first = _drawFirst();
    accused = null;
  }

  int _drawFirst() => playersIn[_random.nextInt(playersIn.length)];

  SecretWord _drawPair() {
    var fresh = freshPair?.call();
    while (fresh != null && _played.has(fresh.word)) {
      fresh = freshPair?.call();
    }
    if (fresh != null) {
      _played.add(fresh.word);
      return fresh;
    }
    return _played.draw(
      impostorBank,
      nameOf: (pair) => pair.word,
      random: _random,
    );
  }
}
