import 'package:material_ui/material_ui.dart';

import '../words/word_kind.dart';

import '../theme.dart';

/// The picture on the card of a game.
enum GameArt {
  tiles,
  mime,
  drawing,
  forbidden,
  hangman,
  goose,
  forehead,
  impostor,
  riddle,
  oneWord,
}

/// What a game shows of itself: on its menu card and on its first screen.
class GameInfo {
  const GameInfo({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.art,
    this.words,
    this.task = '',
  });

  /// What the player does with the secret word, above it (« Mime ce mot »).
  final String task;

  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final GameArt art;

  /// The words the AI writes for this game, null when it needs none.
  final WordKind? words;
}

const twoLettersInfo = GameInfo(
  title: 'Deux lettres',
  description: 'Le premier qui buzze avec un mot qui les contient marque.',
  icon: Icons.sort_by_alpha_rounded,
  color: AppColors.peach,
  art: GameArt.tiles,
);

const mimesInfo = GameInfo(
  title: 'Mimes',
  description: 'Fais deviner un mot sans parler.',
  icon: Icons.theater_comedy_rounded,
  color: Color(0xFFB8D8C2),
  art: GameArt.mime,
  words: WordKind.mime,
  task: 'Mime ce mot',
);

const drawingInfo = GameInfo(
  title: 'Dessin à deviner',
  description: 'Dessine, ton équipe devine.',
  icon: Icons.brush_rounded,
  color: Color(0xFFD5C6EC),
  art: GameArt.drawing,
  words: WordKind.drawing,
  task: 'Dessine ce mot',
);

const forbiddenInfo = GameInfo(
  title: 'Tabou',
  description: 'Fais deviner sans dire les mots tabous.',
  icon: Icons.block_rounded,
  color: Color(0xFFF0D59A),
  art: GameArt.forbidden,
  words: WordKind.forbidden,
  task: 'Fais deviner ce mot',
);

const foreheadInfo = GameInfo(
  title: 'Qui suis-je ?',
  description: 'Pose des questions, ton équipe répond par oui ou par non.',
  icon: Icons.psychology_alt_rounded,
  color: Color(0xFFD3DC9A),
  art: GameArt.forehead,
  words: WordKind.forehead,
);

const hangmanInfo = GameInfo(
  title: 'Pendu',
  description: 'Trouve le mot lettre par lettre.',
  icon: Icons.spellcheck_rounded,
  color: Color(0xFFB9D3EA),
  art: GameArt.hangman,
  words: WordKind.hangman,
);

const gooseInfo = GameInfo(
  title: "Jeu de l'oie",
  description: 'Avance au dé, relève actions et vérités.',
  icon: Icons.casino_rounded,
  color: Color(0xFFF1B8C6),
  art: GameArt.goose,
  words: WordKind.actionOrTruth,
);

const impostorInfo = GameInfo(
  title: "L'imposteur",
  description: "Un joueur n'a pas le même mot. Démasquez-le.",
  icon: Icons.theater_comedy_outlined,
  color: Color(0xFFE9B29A),
  art: GameArt.impostor,
  words: WordKind.impostor,
);

const riddleInfo = GameInfo(
  title: 'Devinettes',
  description: 'Le téléphone lit trois indices, trouve la réponse.',
  icon: Icons.question_mark_rounded,
  color: Color(0xFFC9CDF0),
  art: GameArt.riddle,
  words: WordKind.riddle,
);

const oneWordInfo = GameInfo(
  title: 'Un mot',
  description: 'Fais deviner le mot avec un seul mot à chaque tour.',
  icon: Icons.short_text_rounded,
  color: Color(0xFFA8DCD9),
  art: GameArt.oneWord,
  words: WordKind.oneWord,
);
