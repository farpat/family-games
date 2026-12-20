import 'dart:math';

/// True when one of the [heard] sentences says [answer]. Articles, accents
/// and plurals do not count, and one small mistake of the phone is forgiven.
bool saysAnswer(String answer, List<String> heard) =>
    _shortForms(answer).any((form) => _says(form, heard));

/// The answer, and the answer without the common nouns before its proper
/// noun: « Le château de Versailles » is also « Versailles », « La tour
/// Eiffel » is also « Eiffel ».
List<String> _shortForms(String answer) {
  final words = answer.split(RegExp(r"[\s']+"));
  final forms = [answer];
  for (var start = 1; start < words.length; start++) {
    final before = words[start - 1];
    // Only an article or lower case words go: « Marie Curie » stays whole.
    final first = before.isEmpty ? '' : before[0];
    if (first != first.toLowerCase() &&
        !_articles.contains(before.toLowerCase())) {
      break;
    }
    final rest = words.skip(start).join(' ');
    final head = rest.isEmpty ? '' : rest[0];
    if (head != head.toUpperCase() || head == head.toLowerCase()) continue;
    forms.add(rest);
    break;
  }
  return forms;
}

bool _says(String answer, List<String> heard) {
  final wanted = _words(answer);
  if (wanted.isEmpty) return false;
  final target = wanted.join(' ');
  // About one letter in five may be wrong; none in a short word, where one
  // letter makes another word (lune, dune).
  final allowed = target.length ~/ 5;
  for (final sentence in heard) {
    final words = _words(sentence);
    // Every group of words as long as the answer, give or take one word.
    for (var size = wanted.length - 1; size <= wanted.length + 1; size++) {
      if (size < 1) continue;
      for (var start = 0; start + size <= words.length; start++) {
        final part = words.sublist(start, start + size).join(' ');
        if (_distance(part, target) <= allowed) return true;
      }
    }
  }
  return false;
}

const _articles = {'le', 'la', 'les', 'l', 'un', 'une', 'des', 'du', 'de', 'd'};

const _accents = {
  'à': 'a', 'â': 'a', 'ä': 'a', 'ç': 'c', 'é': 'e', 'è': 'e', 'ê': 'e', //
  'ë': 'e', 'î': 'i', 'ï': 'i', 'ô': 'o', 'ö': 'o', 'ù': 'u', 'û': 'u', //
  'ü': 'u', 'ÿ': 'y', 'œ': 'oe', 'æ': 'ae',
};

/// The words without articles, accents nor the s or x of a plural.
List<String> _words(String text) {
  final plain = text
      .toLowerCase()
      .split('')
      .map((letter) => _accents[letter] ?? letter)
      .join()
      .replaceAll(RegExp('[^a-z0-9]+'), ' ');
  return [
    for (final word in plain.split(' '))
      if (word.isNotEmpty && !_articles.contains(word))
        word.length > 3 && (word.endsWith('s') || word.endsWith('x'))
            ? word.substring(0, word.length - 1)
            : word,
  ];
}

/// Letters to add, remove or change to go from [a] to [b].
int _distance(String a, String b) {
  var row = List.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final next = [i, ...List.filled(b.length, 0)];
    for (var j = 1; j <= b.length; j++) {
      final change = a[i - 1] == b[j - 1] ? 0 : 1;
      next[j] = min(min(next[j - 1] + 1, row[j] + 1), row[j - 1] + change);
    }
    row = next;
  }
  return row[b.length];
}
