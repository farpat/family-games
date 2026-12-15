import 'dart:io';

import 'package:family_games/words/secret_word.dart';
import 'package:family_games/words/word_kind.dart';
import 'package:family_games/words/word_stock.dart';
import 'package:family_games/words/word_writer.dart';
import 'package:flutter_test/flutter_test.dart';

class WordWriterSpy implements WordWriter {
  WordWriterSpy(this.answer);

  List<SecretWord> Function() answer;
  final List<List<String>> played = [];

  @override
  Future<List<SecretWord>> write(
    WordKind kind, {
    required List<String> played,
  }) async {
    this.played.add(played);
    return answer();
  }
}

List<SecretWord> words(String prefix, int count) => [
  for (var i = 0; i < count; i++) SecretWord('Animal', '$prefix$i'),
];

void main() {
  test('gives nothing before the first answer, then the new words', () async {
    final stock = WordStock(writer: WordWriterSpy(() => words('Mot', 10)));

    expect(stock.take(WordKind.mime), isNull);
    await stock.refill(WordKind.mime);

    expect(stock.take(WordKind.mime)!.word, startsWith('Mot'));
    // The other games have their own words.
    expect(stock.take(WordKind.drawing), isNull);
  });

  test('asks once at a time, and only when few words are left', () async {
    final writer = WordWriterSpy(() => words('Mot', 10));
    final stock = WordStock(writer: writer);

    await Future.wait([
      stock.refill(WordKind.mime),
      stock.refill(WordKind.mime),
    ]);
    await stock.refill(WordKind.mime);

    expect(writer.played, hasLength(1));
  });

  test('never gives a played word again', () async {
    final writer = WordWriterSpy(() => words('Mot', 1));
    final stock = WordStock(writer: writer);
    await stock.refill(WordKind.mime);
    expect(stock.take(WordKind.mime)!.word, 'Mot0');
    await stock.refill(WordKind.mime);

    expect(writer.played.last, ['Mot0']);
    expect(stock.take(WordKind.mime), isNull);
  });

  test('gives only the themes asked, and asks for more of them', () async {
    final writer = WordWriterSpy(
      () => [
        ...words('Mot', 10),
        const SecretWord('Vérité à 1', 'Quel est ton plat préféré ?'),
      ],
    );
    final stock = WordStock(writer: writer);
    await stock.refill(WordKind.actionOrTruth);

    const themes = {'Vérité à 1', 'Vérité à 2'};
    expect(
      stock.take(WordKind.actionOrTruth, themes: themes)!.theme,
      'Vérité à 1',
    );
    // Ten other cards are left, but none of these themes.
    expect(writer.played, hasLength(2));
    expect(stock.take(WordKind.actionOrTruth, themes: themes), isNull);
  });

  test('a failure gives no word and is not retried at once', () async {
    final writer = WordWriterSpy(() => throw const SocketException('Off'));
    final stock = WordStock(writer: writer);

    await stock.refill(WordKind.mime);

    expect(stock.take(WordKind.mime), isNull);
    expect(writer.played, hasLength(1));
  });

  test('keeps the words and the played ones for the next evening', () async {
    final folder = Directory.systemTemp.createTempSync();
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/words.json');
    final stock = WordStock(
      writer: WordWriterSpy(
        () => [
          for (var i = 0; i < 10; i++)
            SecretWord('Objet', 'Mot$i', const ['A', 'B', 'C', 'D', 'E']),
        ],
      ),
      file: file,
    );
    await stock.refill(WordKind.forbidden);
    final first = stock.take(WordKind.forbidden)!;

    final next = WordStock(writer: null, file: file);
    final left = [for (var i = 0; i < 9; i++) next.take(WordKind.forbidden)!];

    expect(left.map((word) => word.word), isNot(contains(first.word)));
    expect(left.first.forbidden, ['A', 'B', 'C', 'D', 'E']);
    expect(next.take(WordKind.forbidden), isNull);
  });

  test('drops the saved words that break the rules of today', () {
    final folder = Directory.systemTemp.createTempSync();
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/words.json')
      ..writeAsStringSync(
        '{"actionOrTruth": {"seen": [], "ready": ['
        '{"theme": "Vérité à 1", "word": "Quel animal serais-tu ?"}, '
        '{"theme": "Vérité à 1", "word": "Quel est ton pire défaut ?"}]}}',
      );
    final stock = WordStock(writer: null, file: file);

    expect(
      stock.take(WordKind.actionOrTruth)!.word,
      'Quel est ton pire défaut ?',
    );
    expect(stock.take(WordKind.actionOrTruth), isNull);
  });

  test('a broken file does not stop the game', () {
    final folder = Directory.systemTemp.createTempSync();
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}/words.json')..writeAsStringSync('{');

    expect(WordStock(writer: null, file: file).take(WordKind.mime), isNull);
  });
}
