import 'dart:math';

import 'package:family_games/games/goose/goose_board.dart';
import 'package:family_games/games/goose/goose_cards.dart';
import 'package:family_games/games/goose/goose_game.dart';
import 'package:family_games/games/team.dart';
import 'package:flutter_test/flutter_test.dart';

/// A die that gives these faces, then always the last one. The other draws
/// take the first choice.
class FakeDie implements Random {
  FakeDie(this.faces);

  final List<int> faces;

  @override
  int nextInt(int max) {
    if (max != 6) return 0;
    return (faces.length > 1 ? faces.removeAt(0) : faces.first) - 1;
  }

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}

void main() {
  GooseGame gameWith(List<int> faces, {bool alone = false}) =>
      GooseGame(squares: 28, alone: alone, random: FakeDie(faces));

  void play(GooseGame game) {
    game.roll();
    while (game.phase == GoosePhase.moving) {
      game.step();
    }
  }

  test('a plain square gives the turn to the other team', () {
    final game = gameWith([2]);
    play(game);
    expect(game.positionOf(Team.blue), 2);
    expect(game.team, Team.red);
    expect(game.phase, GoosePhase.ready);
  });

  for (final (success, position, news) in [
    (true, 5, GooseNews.success),
    (false, 2, GooseNews.failure),
  ]) {
    test('a card judged $success leaves the pawn on $position', () {
      final game = gameWith([5]);
      play(game);
      expect(game.phase, GoosePhase.choosing);
      game.choose(ChallengeKind.action);
      expect(game.challenge!.kind, ChallengeKind.action);
      game.judge(success: success);
      expect(game.positionOf(Team.blue), position);
      expect(game.news, news);
      expect(game.team, Team.red);
    });
  }

  for (final alone in [true, false]) {
    test('the truths ask ${alone ? 'a player alone' : 'a team'}', () {
      final game = gameWith([5], alone: alone);
      play(game);
      game.choose(ChallengeKind.truth);
      expect(game.challenge!.together, !alone);
      game.changeCard();
      expect(game.challenge!.together, !alone);
    });
  }

  test('a team changes its card once a turn, for the same kind', () {
    final game = gameWith([5]);
    play(game);
    game.choose(ChallengeKind.truth);
    final first = game.challenge!.text;
    game.changeCard();
    final second = game.challenge!;
    expect(second.text, isNot(first));
    expect(second.kind, ChallengeKind.truth);
    expect(game.canChangeCard, isFalse);
    game.changeCard();
    expect(game.challenge, same(second));

    game.judge(success: true);
    play(game);
    game.choose(ChallengeKind.action);
    expect(game.canChangeCard, isTrue);
  });

  test('a failed card costs more near the end', () {
    // Each team goes to 6, a goose, then 12. Blue: 18, a goose, then 21.
    final game = gameWith([6, 6, 6, 6, 6, 3]);
    for (var i = 0; i < 6; i++) {
      play(game);
    }
    game.choose(ChallengeKind.action);
    expect(game.challenge!.level, 3);
    game.judge(success: false);
    expect(game.lost, 5);
    expect(game.positionOf(Team.blue), 16);
  });

  for (final (action, second, third) in [
    ('Fais 10 pompes', 'Fais 15 pompes', 'Fais 20 pompes'),
    ('Fais 3 grimaces', 'Fais 5 grimaces', 'Fais 6 grimaces'),
    ('Fais 20 sauts', 'Fais 30 sauts', 'Fais 30 sauts'),
    ('Faites 10 tours', 'Faites 10 tours', 'Faites 10 tours'),
    (
      'Tiens 20 secondes sur un pied',
      'Tiens 30 secondes sur un pied',
      'Tiens 40 secondes sur un pied',
    ),
    (
      'Dites 10 animaux en 15 secondes',
      'Dites 10 animaux en 15 secondes',
      'Dites 10 animaux en 15 secondes',
    ),
    // Round numbers only: nobody counts 23 seconds.
    (
      'Reste 15 secondes sans cligner des yeux',
      'Reste 25 secondes sans cligner des yeux',
      'Reste 30 secondes sans cligner des yeux',
    ),
    // More would make a child fall.
    (
      'Tourne 5 fois sur toi-même',
      'Tourne 5 fois sur toi-même',
      'Tourne 5 fois sur toi-même',
    ),
  ]) {
    test('"$action" gets harder', () {
      expect(harden(action, 1), action);
      expect(harden(action, 2), second);
      expect(harden(action, 3), third);
    });
  }

  test('a failed card never goes behind the start', () {
    final game = gameWith([1]);
    play(game);
    game.choose(ChallengeKind.truth);
    game.judge(success: false);
    expect(game.positionOf(Team.blue), 0);
  });

  test('the goose gives another roll', () {
    final game = gameWith([6]);
    play(game);
    expect(game.news, GooseNews.goose);
    expect(game.team, Team.blue);
    expect(game.phase, GoosePhase.ready);
  });

  test('the well makes the team miss one turn', () {
    // Blue: 6 (goose) then 4 = 10, the well.
    final game = gameWith([6, 4, 2, 2, 2]);
    play(game);
    play(game);
    expect(game.news, GooseNews.well);
    expect(game.team, Team.red);
    play(game);
    expect(game.skipped, Team.blue);
    expect(game.team, Team.red);
    play(game);
    expect(game.team, Team.blue);
  });

  test('a failed card is still told when the other team is in the well', () {
    final game = gameWith([6, 4, 5]);
    for (var i = 0; i < 3; i++) {
      play(game);
    }
    game.choose(ChallengeKind.action);
    game.judge(success: false);
    expect(game.news, GooseNews.failure);
    expect(game.newsTeam, Team.red);
    expect(game.skipped, Team.blue);
    expect(game.team, Team.red);
  });

  test('both teams in the well miss a turn each', () {
    final game = gameWith([6, 4, 6, 4]);
    for (var i = 0; i < 4; i++) {
      play(game);
    }
    expect(game.news, GooseNews.well);
    expect(game.team, Team.blue);
  });

  test('the first team at the end wins, even with a bigger number', () {
    final game = gameWith([6]);
    // 6 and 18 are geese, 12 and 24 are plain.
    while (game.phase != GoosePhase.won) {
      play(game);
    }
    expect(game.team, Team.blue);
    expect(game.positionOf(Team.blue), 27);
    game.restart();
    expect(game.positionOf(Team.blue), 0);
    expect(game.team, Team.red);
  });

  test('the bank has a deck for each kind, without doubles', () {
    expect(challengeBank.keys, ChallengeKind.values.toSet());
    final cards = [
      for (final deck in challengeBank.values) ...[...deck.alone, ...deck.team],
    ];
    expect(cards.toSet(), hasLength(cards.length));
  });

  // Words that talk to several players.
  final toAll = RegExp(
    r'(?<!\p{L})(vous|votre|vos|faites|dites)(?!\p{L})|ez(?!\p{L})',
    caseSensitive: false,
    unicode: true,
  );
  // Words that talk to one player.
  final toOne = RegExp(
    r"(?<!\p{L})((tu|te|toi|ton|ta|tes)(?!\p{L})|t')",
    unicode: true,
  );

  for (final MapEntry(key: kind, value: deck) in challengeBank.entries) {
    for (final alone in [true, false]) {
      final texts = alone ? deck.alone : deck.team;
      final who = alone ? 'a player alone' : 'a team';
      test('the ${kind.label} cards for $who follow the rules', () {
        final truth = kind == ChallengeKind.truth;
        for (final text in texts) {
          expect(text.length, lessThanOrEqualTo(70), reason: text);
          // Only a question can be a truth.
          expect(text.endsWith('?'), truth, reason: text);
          // The card talks to the players who play it.
          expect(toAll.hasMatch(text), !alone, reason: text);
          if (truth) {
            // About real life, not about what could be.
            expect(
              text,
              isNot(contains(RegExp(r'\bsi (tu|vous)\b|\w{2,}rai(s|t|ent)\b'))),
              reason: text,
            );
            // A player alone talks about themselves; a team points at one.
            if (alone) {
              expect(text, contains(toOne), reason: text);
            } else {
              expect(text, startsWith('Qui de votre équipe '), reason: text);
            }
            continue;
          }
          // The other team counts: an action has a number.
          expect(text, contains(RegExp(r'\d')), reason: text);
          // Any team plays it: no card for exactly 2 or 3 players.
          expect(
            text,
            isNot(contains(RegExp('dos à dos|face à face'))),
            reason: text,
          );
          // Children play: nobody falls on their head.
          expect(
            text,
            isNot(
              contains(
                RegExp(
                  r'poirier(?!.*\bmur\b)|pyramide|salto|roulade|en arrière',
                  caseSensitive: false,
                ),
              ),
            ),
            reason: text,
          );
        }
      });
    }
  }

  for (final MapEntry(key: squares, value: (columns, rows))
      in gooseGrids.entries) {
    test('the path of $squares squares fills its board, step by step', () {
      final path = spiral(columns, rows);
      expect(path, hasLength(squares));
      expect(path.toSet(), hasLength(squares));
      for (var i = 1; i < path.length; i++) {
        final ((x, y), (lastX, lastY)) = (path[i], path[i - 1]);
        expect((x - lastX).abs() + (y - lastY).abs(), 1);
      }
    });
  }
}
