import 'secret_word.dart';
import 'word_kind.dart';

/// Writes new words for a game.
abstract interface class WordWriter {
  /// [played] are words to avoid. Throws when no word can be written.
  Future<List<SecretWord>> write(WordKind kind, {required List<String> played});
}
