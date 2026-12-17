import 'dart:math';

import 'package:family_games/games/team.dart';
import 'package:family_games/games/two_letters/two_letters_game.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a round has a theme and two different letters', () {
    final game = TwoLettersGame(random: Random(1));
    for (var i = 0; i < 50; i++) {
      expect(themes, contains(game.theme));
      expect(game.firstLetter, isNot(game.secondLetter));
      game.skip();
    }
  });

  test('the same theme never comes twice in a row', () {
    final game = TwoLettersGame(random: Random(2));
    for (var i = 0; i < 50; i++) {
      final previous = game.theme;
      game.skip();
      expect(game.theme, isNot(previous));
    }
  });

  test('only the first team to buzz takes the hand', () {
    final game = TwoLettersGame(random: Random(3));
    game.buzz(Team.red);
    game.buzz(Team.blue);
    expect(game.buzzedTeam, Team.red);
  });

  test('a score is fixed by hand and never goes below zero', () {
    final game = TwoLettersGame(random: Random(6));
    game.addPoint(Team.red);
    game.addPoint(Team.red);
    game.removePoint(Team.red);
    game.removePoint(Team.blue);
    expect(game.scoreOf(Team.red), 1);
    expect(game.scoreOf(Team.blue), 0);
  });

  test('a right answer scores and starts a new round', () {
    final game = TwoLettersGame(random: Random(4));
    game.accept();
    expect(game.round, 1);
    game.buzz(Team.red);
    game.accept();
    expect(game.scoreOf(Team.red), 1);
    expect(game.round, 2);
    expect(game.buzzedTeam, isNull);
  });

  test('a wrong answer gives the hand back to both teams', () {
    final game = TwoLettersGame(random: Random(5));
    game.buzz(Team.blue);
    game.reject();
    expect(game.buzzedTeam, isNull);
    expect(game.round, 1);
    game.buzz(Team.red);
    expect(game.buzzedTeam, Team.red);
  });
}
