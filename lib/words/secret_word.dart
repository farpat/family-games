/// A word to guess, with its theme and, for Tabou, its forbidden words.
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

  /// The most obvious first. Empty for the other games.
  final List<String> forbidden;

  Map<String, Object> toJson() => {
    'theme': theme,
    'word': word,
    'forbidden': forbidden,
  };
}
