import 'dart:math';

import 'package:flutter/foundation.dart';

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
    this.closeWord = true,
    this.freshPair,
    Random? random,
  }) : scores = List.filled(names.length, 0),
       _random = random ?? Random() {
    _draw();
  }

  static const fewestPlayers = 3;

  final List<String> names;
  final List<int> scores;

  /// True when the impostor gets a close word and does not know their role.
  /// False when they only know the theme.
  final bool closeWord;

  /// A new pair of the AI. The bank is used when there is none.
  final SecretWord? Function()? freshPair;
  final Random _random;
  final Set<String> _used = {};

  ImpostorPhase phase = ImpostorPhase.deal;
  late String theme;
  late String word;

  /// The close word.
  late String decoy;
  late int impostor;

  /// Who speaks first.
  late int first;

  /// The player the group pointed at.
  int? accused;

  bool get caught => accused == impostor;

  /// What a player reads, null for an impostor with no word.
  String? wordOf(int player) => player != impostor
      ? word
      : closeWord
      ? decoy
      : null;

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
    _used.add(pair.word);
    theme = pair.theme;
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
    while (fresh != null && _used.contains(fresh.word)) {
      fresh = freshPair?.call();
    }
    if (fresh != null) return fresh;
    var left = impostorBank.where((pair) => !_used.contains(pair.word));
    if (left.isEmpty) {
      _used.clear();
      left = impostorBank;
    }
    return left.elementAt(_random.nextInt(left.length));
  }
}
