import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../saved_file.dart';

/// The cards a game has already played, kept from one evening to the next: no
/// card of its bank comes back before all the others.
class PlayedCards {
  PlayedCards({this.file}) {
    _load();
  }

  /// The cards of one game of the app: each game has its own file.
  PlayedCards.saved(String game) : this(file: savedFile('played_$game.json'));

  final File? file;
  final Set<String> _names = {};

  bool has(String name) => _names.contains(name);

  void add(String name) {
    if (_names.add(name)) _save();
  }

  /// A random card of [bank] not played yet. Once every card was played, they
  /// all come back.
  T draw<T>(
    Iterable<T> bank, {
    required String Function(T card) nameOf,
    required Random random,
  }) {
    var left = bank.where((card) => !has(nameOf(card))).toList();
    if (left.isEmpty) {
      _names.removeAll(bank.map(nameOf));
      left = bank.toList();
    }
    final card = left[random.nextInt(left.length)];
    add(nameOf(card));
    return card;
  }

  void _load() {
    final file = this.file;
    if (file == null || !file.existsSync()) return;
    try {
      _names.addAll((jsonDecode(file.readAsStringSync()) as List).cast());
    } catch (error) {
      // The game goes on: some cards may only come back too early.
      debugPrint('The played cards are lost: $error');
    }
  }

  void _save() {
    try {
      file?.writeAsStringSync(jsonEncode(_names.toList()));
    } on FileSystemException catch (error) {
      debugPrint('The played cards are not saved: $error');
    }
  }
}
