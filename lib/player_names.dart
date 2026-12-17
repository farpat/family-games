import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// The names of the last players, kept from one game and one evening to the
/// next.
class PlayerNames {
  PlayerNames({this.file});

  static final shared = PlayerNames(
    // Tests do not write on the disk.
    file: Platform.environment.containsKey('FLUTTER_TEST')
        ? null
        : File('${Directory.systemTemp.path}/players.json'),
  );

  final File? file;

  List<String> _names = const [];

  /// Empty before the first game.
  List<String> load() {
    final file = this.file;
    if (_names.isNotEmpty || file == null || !file.existsSync()) return _names;
    try {
      _names = (jsonDecode(file.readAsStringSync()) as List).cast<String>();
      return _names = _names.toList();
    } catch (error) {
      debugPrint('The saved players are lost: $error');
      return _names = const [];
    }
  }

  void save(List<String> names) {
    _names = List.of(names);
    try {
      file?.writeAsStringSync(jsonEncode(names));
    } on FileSystemException catch (error) {
      debugPrint('The players are not saved: $error');
    }
  }
}

/// The names as the game shows them: an empty one becomes « Joueur 2 », and
/// two players never have the same name.
List<String> cleanNames(List<String> typed) {
  final names = <String>[];
  for (final (index, text) in typed.indexed) {
    final name = text.trim().isEmpty ? 'Joueur ${index + 1}' : text.trim();
    var unique = name;
    for (var i = 2; names.contains(unique); i++) {
      unique = '$name $i';
    }
    names.add(unique);
  }
  return names;
}
