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

  /// Imposteur: the close word. Devinettes: the 3 clues. Empty for the other
  /// games.
  final List<String> forbidden;

  Map<String, Object> toJson() => {
    'theme': theme,
    'word': word,
    'forbidden': forbidden,
  };
}
