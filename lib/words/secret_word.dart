/// A word to guess, with its theme and the words that go with it.
class SecretWord {
  const SecretWord(this.theme, this.word, [this.forbidden = const []]);

  SecretWord.fromJson(Map<String, Object?> json)
    : this(
        json['theme']! as String,
        json['word']! as String,
        (json['forbidden'] as List<Object?>? ?? const []).cast<String>(),
      );

  final String theme;
  final String word;

  /// Tabou: the forbidden words, the most obvious first. Imposteur: the close
  /// word. Empty for the other games.
  final List<String> forbidden;

  Map<String, Object> toJson() => {
    'theme': theme,
    'word': word,
    'forbidden': forbidden,
  };
}
