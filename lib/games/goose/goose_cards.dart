import 'dart:math';

import '../../words/secret_word.dart';

enum ChallengeKind {
  action('Action'),
  truth('Vérité');

  const ChallengeKind(this.label);

  final String label;

  /// The theme of the cards played by [players] players of the team.
  String themeFor(int players) => '$label à $players';

  /// The themes a team can play when it has [teamSize] players.
  Set<String> themesUpTo(int teamSize) => {
    for (var players = 1; players <= teamSize; players++) themeFor(players),
  };
}

/// A card of the goose game: what to do, and how many players do it.
class Challenge {
  const Challenge(this.kind, this.players, this.text, [this.level = 1]);

  /// A card of the AI: its theme ends with the number of players.
  Challenge.fromWord(ChallengeKind kind, SecretWord card)
    : this(kind, int.parse(card.theme.split(' ').last), card.word);

  final ChallengeKind kind;
  final int players;
  final String text;

  /// From 1 to 3: the end of the race is harder.
  final int level;

  /// How far a failed card sends the pawn back.
  int get penalty => level + 2;

  /// The same card, harder.
  Challenge atLevel(int level) => Challenge(
    kind,
    players,
    kind == ChallengeKind.action ? harden(text, level) : text,
    level,
  );

  String get title =>
      '${kind.label} à $players joueur${players > 1 ? 's' : ''}';

  /// How the card is played.
  String get rule => switch ((kind, players)) {
    (ChallengeKind.action, 1) => 'Choisissez un joueur de votre équipe.',
    (ChallengeKind.action, _) => 'Choisissez $players joueurs de votre équipe.',
    (ChallengeKind.truth, 1) =>
      "Un joueur répond. L'autre équipe le croit : c'est réussi.",
    (ChallengeKind.truth, _) =>
      '$players joueurs donnent un nom en même temps : le même, c\'est réussi.',
  };
}

/// Raises the number of an action: 10 push-ups, then 15, then 20.
String harden(String action, int level) {
  final numbers = RegExp(r'\d+').allMatches(action).toList();
  // With two numbers, or a time limit, more is not always harder.
  if (numbers.length != 1 || RegExp(r'\ben \d+ s').hasMatch(action)) {
    return action;
  }
  final number = numbers.single;
  final value = int.parse(number[0]!);
  // Children play too.
  final most = switch (action) {
    _ when RegExp(r'\btours?\b').hasMatch(action) => 10,
    _ when action.contains('pompes') => 20,
    _ when RegExp('poirier|planche|chaise').hasMatch(action) => 30,
    _ when action.contains('seconde') => 45,
    _ => 30,
  };
  final harder = max(value, min(most, (value * (level + 1) / 2).round()));
  return action.replaceRange(number.start, number.end, '$harder');
}

/// The cards used without network or when the AI has no more.
const challengeBank = <String, List<String>>{
  'Action à 1': [
    'Fais 20 sauts',
    'Fais 10 pompes',
    'Fais 10 squats',
    'Fais le poirier contre un mur pendant 20 secondes',
    'Tiens 30 secondes sur un pied',
    'Cours sur place pendant 20 secondes',
    'Fais le tour de la pièce 2 fois à cloche-pied',
    'Reste 15 secondes sans cligner des yeux',
    'Fais 3 grimaces différentes',
    'Touche tes pieds 10 fois sans plier les genoux',
    'Dis 5 prénoms qui commencent par M en 10 secondes',
    'Fais la chaise contre un mur pendant 20 secondes',
    'Dis 3 fois très vite : un chasseur sachant chasser',
    'Garde la même note pendant 10 secondes',
    'Danse sans musique pendant 20 secondes',
  ],
  'Action à 2': [
    'Faites 10 sauts en vous tenant la main',
    'Faites 10 squats face à face, en même temps',
    'Regardez-vous 20 secondes dans les yeux sans rire',
    'Tenez 20 secondes sur un pied en vous tenant la main',
    'Faites 15 tapes dans les mains sans vous tromper',
    'Levez-vous dos à dos 3 fois, sans les mains',
    'Comptez ensemble de 20 à 0 sans vous tromper',
    'Faites 5 pompes en même temps',
    'Faites 2 fois le tour de la table à cloche-pied',
    'Tenez la planche ensemble pendant 20 secondes',
    'Dansez un slow pendant 20 secondes',
    'Dites 10 animaux en 15 secondes',
    'Faites la même grimace pendant 10 secondes',
    'Marchez collés dos à dos pendant 10 pas',
  ],
  'Action à 3': [
    'Faites 10 sauts exactement en même temps',
    'Faites 10 squats en vous tenant par les épaules',
    'Faites 3 fois la chenille autour de la table',
    'Tenez 20 secondes sur un pied, tous les trois',
    'Faites 3 olas de suite sans vous tromper',
    'Chantez une chanson en chœur pendant 20 secondes',
    'Restez 30 secondes sans rire ni parler',
    'Faites 6 pompes, tous les trois au même rythme',
    'Faites la chaise contre un mur pendant 20 secondes',
    'Dites 15 fruits ou légumes en 20 secondes',
    'Faites 3 tours sur vous-mêmes en même temps',
    'Courez sur place pendant 20 secondes',
    'Dansez la même danse pendant 20 secondes',
    'Levez-vous et asseyez-vous 10 fois, au même rythme',
  ],
  'Vérité à 1': [
    'Quel est ton plus grand défaut ?',
    "Qu'as-tu fait récemment en cachette ?",
    'Quel est ton dernier mensonge ?',
    'Quelle est ta plus grosse bêtise ?',
    'De quoi as-tu peur sans oser le dire ?',
    "Quelle est ta plus grande honte à l'école ou au travail ?",
    "Qui, dans cette pièce, t'énerve le plus vite ?",
    'Quel cadeau as-tu détesté en disant merci ?',
    "Qu'as-tu cassé sans jamais l'avouer ?",
    'Quelle excuse inventes-tu pour éviter une corvée ?',
    'Quel plat de la famille manges-tu par politesse ?',
    'Quelle manie caches-tu aux autres ?',
    'Quand as-tu triché à un jeu pour la dernière fois ?',
    'Pour quelle raison ridicule as-tu déjà pleuré ?',
  ],
  'Vérité à 2': [
    'Qui de vous deux ment le mieux ?',
    'Qui de vous deux est le plus drôle ?',
    'Qui de vous deux est le plus généreux ?',
    'Qui de vous deux console le mieux les autres ?',
    'Qui de vous deux se fâche le moins rapidement ?',
    'Qui de vous deux pardonne le plus vite ?',
    'Qui de vous deux avoue le moins facilement ses torts ?',
    'Qui de vous deux est le plus mauvais perdant ?',
    'Qui de vous deux boude le plus longtemps ?',
    'Qui de vous deux mange des bonbons en cachette ?',
    'Qui de vous deux accuse toujours les autres ?',
    'Qui de vous deux fait semblant de ne pas entendre ?',
    'Qui de vous deux a fait la plus grosse bêtise ?',
    'Qui de vous deux est le plus jaloux ?',
    'Qui de vous deux se plaint le plus ?',
    'Qui de vous deux a le plus peur du noir ?',
    'Qui de vous deux garde le moins bien un secret ?',
    'Qui de vous deux est le plus paresseux ?',
    'Qui de vous deux se croit toujours le meilleur ?',
    'Qui de vous deux oublie le plus souvent de dire merci ?',
  ],
  'Vérité à 3': [
    'Qui de vous trois est le plus têtu ?',
    'Qui de vous trois est le plus drôle ?',
    'Qui de vous trois est le plus courageux ?',
    'Qui de vous trois donne les meilleurs conseils ?',
    'Qui de vous trois garde le mieux son calme ?',
    'Qui de vous trois supporte le moins la critique ?',
    'Qui de vous trois panique le plus vite ?',
    'Qui de vous trois triche le plus aux jeux ?',
    'Qui de vous trois a le plus mauvais caractère le matin ?',
    'Qui de vous trois évite le plus la vaisselle ?',
    'Qui de vous trois se vexe le plus vite ?',
    'Qui de vous trois est le plus radin ?',
    'Qui de vous trois exagère le plus ses histoires ?',
    'Qui de vous trois coupe le plus la parole ?',
    'Qui de vous trois regarde le plus son téléphone ?',
    'Qui de vous trois prend la plus grosse part de gâteau ?',
    'Qui de vous trois est toujours en retard ?',
    'Qui de vous trois fait le plus de caprices ?',
    'Qui de vous trois accuse le plus souvent les autres ?',
    'Qui de vous trois veut toujours avoir raison ?',
  ],
};
