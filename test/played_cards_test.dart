import 'dart:io';
import 'dart:math';

import 'package:family_games/games/goose/goose_cards.dart';
import 'package:family_games/games/goose/goose_game.dart';
import 'package:family_games/games/hangman/hangman_game.dart';
import 'package:family_games/games/impostor/impostor_game.dart';
import 'package:family_games/games/one_word/one_word_game.dart';
import 'package:family_games/games/riddle/riddle_game.dart';
import 'package:family_games/games/turns/turn_game.dart';
import 'package:family_games/words/played_cards.dart';
import 'package:flutter_test/flutter_test.dart';

/// Takes the first choice each time: only the played cards change the draw.
class FirstChoice implements Random {
  @override
  int nextInt(int max) => 0;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}

void main() {
  late File file;

  setUp(() {
    final folder = Directory.systemTemp.createTempSync();
    addTearDown(() => folder.deleteSync(recursive: true));
    file = File('${folder.path}/played.json');
  });

  String draw(List<String> bank) => PlayedCards(
    file: file,
  ).draw(bank, nameOf: (word) => word, random: Random());

  test('a card does not come back the next evening before the others', () {
    const bank = ['Chat', 'Chien', 'Clé', 'Vélo'];
    // Each draw reads the file again, as a new evening does.
    expect({for (final _ in bank) draw(bank)}, bank.toSet());
    expect(bank, contains(draw(bank)));
  });

  test('a new round of a bank keeps the played cards of another one', () {
    draw(['Chat']);
    draw(['Clé']);
    draw(['Clé']);
    expect(PlayedCards(file: file).has('Chat'), isTrue);
  });

  test('a broken file does not stop the game', () {
    file.writeAsStringSync('{');
    expect(draw(['Chat']), 'Chat');
  });

  group('two evenings of the same game share the played cards:', () {
    final evenings = <String, String Function(PlayedCards played)>{
      'turns': (played) {
        final game = TurnGame(
          bank: const {
            'Animal': ['Chat', 'Chien'],
          },
          played: played,
          random: FirstChoice(),
        )..reveal();
        return game.word;
      },
      'hangman': (played) =>
          HangmanGame(played: played, random: FirstChoice()).word,
      'impostor': (played) {
        final game = ImpostorGame(
          names: ['A', 'B', 'C'],
          tours: 1,
          played: played,
          random: FirstChoice(),
        );
        return ({game.word, game.decoy}.toList()..sort()).join();
      },
      'one word': (played) =>
          (OneWordGame(played: played, random: FirstChoice())..start()).word,
      'riddle': (played) {
        final game = RiddleGame(
          say: (_) async => false,
          silence: () {},
          played: played,
          random: FirstChoice(),
        )..start();
        addTearDown(game.dispose);
        return game.answer;
      },
      'goose': (played) {
        final game = GooseGame(played: played, random: FirstChoice())
          ..roll()
          ..step()
          ..choose(ChallengeKind.action);
        return game.challenge!.text;
      },
    };
    for (final MapEntry(key: name, value: play) in evenings.entries) {
      test(name, () {
        final first = play(PlayedCards(file: file));
        expect(play(PlayedCards(file: file)), isNot(first));
      });
    }
  });
}
