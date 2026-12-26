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
  result,
}

/// Everybody has the same word but one player, who must not be found.
class ImpostorGame extends ChangeNotifier {
  ImpostorGame({
    required this.names,
    this.freshPair,
    PlayedCards? played,
    Random? random,
  }) : _played = played ?? PlayedCards(),
       scores = List.filled(names.length, 0),
       _random = random ?? Random() {
    _draw();
  }

  static const fewestPlayers = 3;

  final List<String> names;
  final List<int> scores;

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
    if (phase != ImpostorPhase.vote) return;
    accused = player;
    if (caught) {
      for (var i = 0; i < names.length; i++) {
        if (i != impostor) scores[i]++;
      }
    } else {
      scores[impostor] += 2;
    }
    _move(ImpostorPhase.vote, ImpostorPhase.result);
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
    first = _random.nextInt(names.length);
    accused = null;
  }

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
