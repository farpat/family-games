import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'groq_word_writer.dart';
import 'secret_word.dart';
import 'word_kind.dart';
import 'word_parser.dart';
import 'word_writer.dart';

const _groqKey = String.fromEnvironment('GROQ_API_KEY');

/// Words of the AI, ready before a game needs them. A game never waits: when
/// the stock is empty (no network, no quota left), it uses its own bank.
class WordStock {
  WordStock({required this.writer, this.file});

  /// The stock of the app. Without a key, the games use their own banks.
  static final shared = _groqKey.isEmpty
      ? WordStock(writer: null)
      : WordStock(
          writer: GroqWordWriter(_groqKey),
          file: File('${Directory.systemTemp.path}/words.json'),
        );

  /// Below this, new words are on their way.
  static const _low = 8;

  /// The same for one part of the themes: it is smaller.
  static const _lowPart = 4;

  /// The oldest words go first: some themes may never be taken.
  static const _readyMax = 60;

  /// Words of past games the AI must not give again.
  static const _seenMax = 300;

  /// The last of them go in the request: more would eat the free quota.
  static const _seenSent = 60;

  /// After a failure, the quota or the network gets some rest.
  static const _rest = Duration(seconds: 30);

  final WordWriter? writer;

  /// Keeps the stock from one evening to the next.
  final File? file;

  late final Map<WordKind, List<SecretWord>> _ready = {
    for (final kind in WordKind.values) kind: [],
  };
  late final Map<WordKind, List<String>> _seen = {
    for (final kind in WordKind.values) kind: [],
  };
  final Map<WordKind, Future<void>> _refills = {};
  final Map<WordKind, DateTime> _failures = {};
  bool _loaded = false;

  /// The next word, or null when the game must use its own bank. With
  /// [themes], only a word of one of them.
  SecretWord? take(WordKind kind, {Set<String>? themes}) {
    _load();
    final ready = _ready[kind]!;
    final index = ready.indexWhere(
      (word) => themes?.contains(word.theme) ?? true,
    );
    final word = index < 0 ? null : ready.removeAt(index);
    if (word != null) {
      final seen = _seen[kind]!..add(word.word);
      if (seen.length > _seenMax) seen.removeAt(0);
      _save();
    }
    refill(kind, themes: themes);
    return word;
  }

  /// Asks for new words when few are left. Never throws.
  Future<void> refill(WordKind kind, {Set<String>? themes}) {
    _load();
    final writer = this.writer;
    final failure = _failures[kind];
    final ready = _ready[kind]!;
    final enough = themes == null
        ? ready.length >= _low
        : ready.where((word) => themes.contains(word.theme)).length >= _lowPart;
    if (writer == null ||
        enough ||
        (failure != null && DateTime.now().difference(failure) < _rest)) {
      return Future.value();
    }
    return _refills[kind] ??= _write(writer, kind).whenComplete(() {
      // No return: it would wait for itself.
      _refills.remove(kind);
    });
  }

  Future<void> _write(WordWriter writer, WordKind kind) async {
    final ready = _ready[kind]!;
    final seen = _seen[kind]!;
    try {
      final known = [...seen, for (final word in ready) word.word];
      final words = await writer.write(
        kind,
        played: known.skip(max(0, known.length - _seenSent)).toList(),
      );
      final names = {
        for (final word in seen) word.toLowerCase(),
        for (final word in ready) word.word.toLowerCase(),
      };
      final fresh = [
        for (final word in words)
          if (names.add(word.word.toLowerCase())) word,
      ];
      if (fresh.isEmpty) throw const FormatException('No new word');
      ready.addAll(fresh..shuffle());
      ready.removeRange(0, max(0, ready.length - _readyMax));
      _failures.remove(kind);
      _save();
    } catch (error) {
      // Any failure has the same answer: the bank of the game.
      debugPrint('No words for ${kind.name}: $error');
      _failures[kind] = DateTime.now();
    }
  }

  void _load() {
    if (_loaded) return;
    _loaded = true;
    final file = this.file;
    if (file == null || !file.existsSync()) return;
    try {
      final saved = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
      for (final kind in WordKind.values) {
        final part = saved[kind.name] as Map<String, Object?>?;
        if (part == null) continue;
        final ready = [
          for (final word in part['ready']! as List)
            // The rules may be stricter since the last evening.
            ?checkCard(kind, SecretWord.fromJson(word as Map<String, Object?>)),
        ];
        final seen = (part['seen']! as List).cast<String>().toList();
        _ready[kind]!.addAll(ready);
        _seen[kind]!.addAll(seen);
      }
    } catch (error) {
      debugPrint('The saved words are lost: $error');
    }
  }

  void _save() {
    try {
      file?.writeAsStringSync(
        jsonEncode({
          for (final kind in WordKind.values)
            kind.name: {'ready': _ready[kind], 'seen': _seen[kind]},
        }),
      );
    } on FileSystemException catch (error) {
      debugPrint('The words are not saved: $error');
    }
  }
}
