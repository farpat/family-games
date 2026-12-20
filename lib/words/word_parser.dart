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
  final longest = kind == WordKind.actionOrTruth ? 80 : 40;
  if (word.isEmpty || word.length > longest) return null;
  // A theme taken out of the game since the last evening.
  if (!kind.themes.contains(card.theme)) return null;
  switch (kind) {
    case WordKind.mime || WordKind.drawing || WordKind.forehead:
      return SecretWord(card.theme, word);
    case WordKind.actionOrTruth:
      // Only a question can be a truth.
      final truth = card.theme.startsWith('Vérité');
      if (truth != word.endsWith('?')) return null;
      // The other team counts: an action has a number.
      if (!truth && !word.contains(RegExp(r'\d'))) return null;
      // The AI writes clumsy sentences with these two turns.
      if (RegExp(
        r'^(Fais|Faites) \d+ secondes|\ba le plus de\b',
      ).hasMatch(word)) {
        return null;
      }
      // Two roles make an action hard to understand.
      if (!truth &&
          RegExp("l'(un|autre)\\b", caseSensitive: false).hasMatch(word)) {
        return null;
      }
      // Children play: nobody falls on their head. A headstand needs a wall.
      if (!truth &&
          RegExp(
            r'poirier(?!.*\bmur\b)|pyramide|acrobat|salto|galipette|roulade|en arrière|sur les épaules',
            caseSensitive: false,
          ).hasMatch(word)) {
        return null;
      }
      // A truth is about real life, not about what could be.
      if (truth &&
          RegExp(
            r"\bsi (tu|vous)\b|\w{2,}rai(s|t|ent)\b|\w{2,}riez\b",
            caseSensitive: false,
          ).hasMatch(word)) {
        return null;
      }
      // A group must give the same answer: the name of one of them.
      if (truth &&
          !card.theme.endsWith(' 1') &&
          !RegExp('^Qui de vous (deux|trois) (?!a déjà)').hasMatch(word)) {
        return null;
      }
      // A card has no final point.
      return SecretWord(card.theme, word.replaceFirst(RegExp(r'\.$'), ''));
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
