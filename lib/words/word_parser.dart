import 'dart:convert';

import 'secret_word.dart';
import 'word_kind.dart';

/// Reads the answer of the AI and keeps only the words a game can use.
List<SecretWord> parseWords(WordKind kind, String answer) {
  final cards = (jsonDecode(answer) as Map<String, Object?>)['cards']! as List;
  return [
    for (final card in cards.cast<Map<String, Object?>>())
      ?checkCard(kind, SecretWord.fromJson(card)),
  ];
}

/// The card as a game shows it, or null when no game can use it.
SecretWord? checkCard(WordKind kind, SecretWord card) {
  final word = _tidy(card.word);
  if (word.isEmpty || word.length > 40) return null;
  // A theme taken out of the game since the last evening.
  if (!kind.themes.contains(card.theme)) return null;
  switch (kind) {
    case WordKind.mime || WordKind.drawing || WordKind.forehead:
      return SecretWord(card.theme, word);
    case WordKind.hangman:
      // Only letters that have a key. Œ is two letters: no fair way to call it.
      final fair = RegExp(r"^[a-zàâäéèêëîïôöùûüÿç' -]{4,14}$");
      return fair.hasMatch(word.toLowerCase())
          ? SecretWord(card.theme, word)
          : null;
    case WordKind.oneWord:
      // One word: « Arc-en-ciel » is one, « Brosse à dents » is not.
      return word.contains(' ') ? null : SecretWord(card.theme, word);
    case WordKind.impostor:
      if (card.forbidden.isEmpty) return null;
      final close = _tidy(card.forbidden.first);
      // With one word inside the other, the clues would be the same.
      if (close.isEmpty || _contains(close, word) || _contains(word, close)) {
        return null;
      }
      return SecretWord(card.theme, word, [close]);
    case WordKind.riddle:
      final clues = [
        for (final clue in card.forbidden)
          _tidy(clue).replaceFirst(RegExp(r'\.$'), ''),
      ];
      // The voice reads them: a clue that names the answer gives it away.
      final name = word.split(RegExp("[ ']")).last;
      if (clues.length != 3 ||
          clues.any(
            (clue) => clue.isEmpty || clue.length > 80 || _contains(clue, name),
          )) {
        return null;
      }
      return SecretWord(card.theme, word, clues);
    case WordKind.forbidden:
      final forbidden = {
        for (final other in card.forbidden) _tidy(other),
      }.where((other) => other.isNotEmpty && !_contains(other, word)).toList();
      if (forbidden.length < 5) return null;
      return SecretWord(card.theme, word, forbidden.take(5).toList());
  }
}

bool _contains(String text, String word) =>
    text.toLowerCase().contains(word.toLowerCase());

/// The font and the keys of the games know plain hyphens and apostrophes.
String _tidy(String text) {
  final plain = text
      .replaceAll(RegExp('[‐‑–]'), '-')
      .replaceAll('’', "'")
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return plain.isEmpty ? plain : plain[0].toUpperCase() + plain.substring(1);
}
