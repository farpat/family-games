import 'dart:math';

import 'package:flutter/foundation.dart';

import 'inquiry_cases.dart';

enum InquiryRole { innocent, culprit, accomplice }

enum InquiryPhase {
  /// The phone goes round: each player reads their card.
  deal,

  /// The clues come one by one, the players talk after each of them.
  clues,
  vote,
  result,
}

/// What a player saw: one true fact about another one.
typedef Sighting = ({int player, TraitKind kind});

/// A culprit hides among the players. Innocents tell the truth, the culprit
/// lies, and what each player saw can prove a lie.
class InquiryGame extends ChangeNotifier {
  InquiryGame({required this.names, this.freshCase, Random? random})
    : scores = List.filled(names.length, 0),
      _random = random ?? Random() {
    _draw();
  }

  static const fewestPlayers = 4;

  /// From this many players, the culprit gets some help.
  static const accompliceFrom = 7;

  final List<String> names;
  final List<int> scores;

  /// A new mystery of the AI. The bank is used when there is none.
  final String? Function()? freshCase;
  final Random _random;
  final Set<String> _used = {};

  InquiryPhase phase = InquiryPhase.deal;
  late String mystery;
  late int culprit;

  /// Null in a small group.
  int? accomplice;

  /// For each player, one value of each kind.
  late List<Map<TraitKind, String>> traits;
  late List<Sighting> sightings;

  /// The order of the clues changes from one case to the next.
  late List<TraitKind> clues;
  int cluesShown = 0;
  int? accused;

  bool get caught => accused == culprit;
  bool get allCluesShown => cluesShown == clues.length;

  InquiryRole roleOf(int player) => player == culprit
      ? InquiryRole.culprit
      : player == accomplice
      ? InquiryRole.accomplice
      : InquiryRole.innocent;

  void endDeal() => _move(InquiryPhase.deal, InquiryPhase.clues);

  void showClue() {
    if (phase != InquiryPhase.clues || allCluesShown) return;
    cluesShown++;
    notifyListeners();
  }

  void vote() {
    if (allCluesShown) _move(InquiryPhase.clues, InquiryPhase.vote);
  }

  /// A draw: the players talk again.
  void talkAgain() => _move(InquiryPhase.vote, InquiryPhase.clues);

  void accuse(int player) {
    if (phase != InquiryPhase.vote) return;
    accused = player;
    for (var i = 0; i < names.length; i++) {
      final innocent = roleOf(i) == InquiryRole.innocent;
      if (caught && innocent) scores[i]++;
      if (!caught && !innocent) scores[i] += 2;
    }
    _move(InquiryPhase.vote, InquiryPhase.result);
  }

  void nextCase() {
    if (phase != InquiryPhase.result) return;
    _draw();
    _move(InquiryPhase.result, InquiryPhase.deal);
  }

  void _move(InquiryPhase from, InquiryPhase to) {
    if (phase != from) return;
    phase = to;
    notifyListeners();
  }

  void _draw() {
    mystery = _drawMystery();
    _used.add(mystery);
    final players = [for (var i = 0; i < names.length; i++) i]
      ..shuffle(_random);
    culprit = players[0];
    accomplice = names.length >= accompliceFrom ? players[1] : null;
    // An honest player must not look like the culprit on every clue: nobody
    // could tell them apart.
    do {
      traits = _drawTraits();
    } while (_twinOfCulprit());
    sightings = _drawSightings();
    clues = [...TraitKind.values]..shuffle(_random);
    cluesShown = 0;
    accused = null;
  }

  String _drawMystery() {
    final fresh = freshCase?.call();
    if (fresh != null && !_used.contains(fresh)) return fresh;
    var left = inquiryCases.where((text) => !_used.contains(text));
    if (left.isEmpty) {
      _used.clear();
      left = inquiryCases;
    }
    return left.elementAt(_random.nextInt(left.length));
  }

  /// Three values of each kind are in play. The culprit always shares theirs
  /// with someone, so a clue alone never names them.
  List<Map<TraitKind, String>> _drawTraits() {
    final drawn = [for (final _ in names) <TraitKind, String>{}];
    for (final kind in TraitKind.values) {
      final values = ([...kind.details]..shuffle(_random)).take(3).toList();
      final others = [for (var i = 0; i < names.length - 1; i++) values[i % 3]]
        ..shuffle(_random);
      for (var i = 0; i < names.length; i++) {
        drawn[i][kind] = i == culprit ? values[0] : others.removeLast();
      }
    }
    return drawn;
  }

  bool _twinOfCulprit() => [
    for (var i = 0; i < names.length; i++)
      if (i != culprit) traits[i],
  ].any((other) => mapEquals(other, traits[culprit]));

  /// Every player saw another one, and was seen by one. An innocent saw the
  /// culprit: their lie can be proved.
  List<Sighting> _drawSightings() {
    final circle = [for (var i = 0; i < names.length; i++) i];
    int witness() =>
        circle[(circle.indexOf(culprit) - 1 + circle.length) % circle.length];
    do {
      circle.shuffle(_random);
    } while (witness() == accomplice);
    return [
      for (var i = 0; i < names.length; i++)
        (
          player: circle[(circle.indexOf(i) + 1) % circle.length],
          kind: TraitKind.values[_random.nextInt(TraitKind.values.length)],
        ),
    ];
  }
}
