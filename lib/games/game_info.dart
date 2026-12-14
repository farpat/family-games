import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// What a game shows of itself: on its menu card and on its first screen.
class GameInfo {
  const GameInfo({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.task = '',
  });

  /// What the player does with the secret word, above it (« Mime ce mot »).
  final String task;

  final String title;
  final String description;
  final IconData icon;
  final Color color;
}

const twoLettersInfo = GameInfo(
  title: 'Deux lettres',
  description: 'Le premier qui buzze avec un mot qui les contient marque.',
  icon: Icons.sort_by_alpha_rounded,
  color: AppColors.peach,
);

const mimesInfo = GameInfo(
  title: 'Mimes',
  description: 'Fais deviner un mot sans parler.',
  icon: Icons.theater_comedy_rounded,
  color: Color(0xFFB8D8C2),
  task: 'Mime ce mot',
);

const drawingInfo = GameInfo(
  title: 'Dessin à deviner',
  description: 'Dessine, ton équipe devine.',
  icon: Icons.brush_rounded,
  color: Color(0xFFD5C6EC),
  task: 'Dessine ce mot',
);

const forbiddenInfo = GameInfo(
  title: 'Tabou',
  description: 'Fais deviner sans dire les mots tabous.',
  icon: Icons.block_rounded,
  color: Color(0xFFF0D59A),
  task: 'Fais deviner ce mot',
);

const hangmanInfo = GameInfo(
  title: 'Pendu',
  description: 'Trouve le mot lettre par lettre.',
  icon: Icons.spellcheck_rounded,
  color: Color(0xFFB9D3EA),
);
