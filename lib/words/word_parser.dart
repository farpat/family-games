import 'dart:convert';

import 'secret_word.dart';
import 'word_kind.dart';

/// Reads the answer of the AI and keeps only the words a game can use.
List<SecretWord> parseWords(WordKind kind, String answer) {
  final cards = (jsonDecode(answer) as Map<String, Object?>)['cards']! as List;
  return [
    for (final card in cards.cast<Map<String, Object?>>())
      ?_clean(kind, SecretWord.fromJson(card)),
  ];
}

SecretWord? _clean(WordKind kind, SecretWord card) {
  final word = _tidy(card.word);
  if (word.isEmpty || word.length > 40) return null;
  switch (kind) {
    case WordKind.mime || WordKind.drawing:
      return SecretWord(card.theme, word);
    case WordKind.hangman:
      // Only letters that have a key. Œ is two letters: no fair way to call it.
      final fair = RegExp(r"^[a-zàâäéèêëîïôöùûüÿç' -]{4,14}$");
      return fair.hasMatch(word.toLowerCase())
          ? SecretWord(card.theme, word)
          : null;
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
