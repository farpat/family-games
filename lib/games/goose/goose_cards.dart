import 'dart:math';

enum ChallengeKind {
  action('Action'),
  truth('Vérité');

  const ChallengeKind(this.label);

  final String label;

  /// The theme of the cards played by [players] players of the team.
  String themeFor(int players) => '$label à $players';
}

/// A card of the goose game: what to do, and how many players do it.
class Challenge {
  const Challenge(this.kind, this.players, this.text, [this.level = 1]);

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

/// All the cards of the game, written by hand: the AI wrote the same few
/// cards again and again.
const challengeBank = <String, List<String>>{
  'Action à 1': [
    'Fais 20 sauts',
    'Fais 10 pompes',
    'Fais 10 squats',
    'Fais le poirier contre un mur pendant 20 secondes',
    'Tiens-toi 30 secondes sur un pied',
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
    'Tiens la planche pendant 20 secondes',
    'Fais 10 sauts en écartant les bras et les jambes',
    'Ne bouge plus du tout pendant 20 secondes',
    'Monte les genoux 20 fois très vite',
    'Récite l\'alphabet en 15 secondes',
    'Compte de 30 à 0 sans te tromper',
    'Dis 5 fruits en 10 secondes',
    'Dis 5 pays en 10 secondes',
    'Tourne 5 fois sur toi-même, puis marche droit',
    'Fais 10 moulinets avec les bras',
    'Siffle pendant 10 secondes sans t\'arrêter',
    'Fais 5 sauts de grenouille',
    'Parle 20 secondes sans dire « euh »',
    'Garde ton sérieux 20 secondes pendant que les autres te font rire',
    'Marche 10 pas sur la pointe des pieds',
    'Marche 10 pas à reculons',
    'Fais 15 sauts à cloche-pied',
    'Lève une jambe tendue pendant 20 secondes',
    'Fais 10 abdominaux',
    'Chante le refrain d\'une chanson pendant 15 secondes',
    'Applaudis 20 fois le plus vite possible',
    'Dis 3 mots qui riment avec « bateau » en 10 secondes',
    'Imite 3 cris d\'animaux différents',
    'Tiens-toi 15 secondes sur la pointe des pieds',
    'Dis ton prénom à l\'envers en 10 secondes',
  ],
  'Action à 2': [
    'Faites 10 sauts en vous tenant la main',
    'Faites 10 squats face à face, en même temps',
    'Regardez-vous 20 secondes dans les yeux sans rire',
    'Tenez-vous 20 secondes sur un pied en vous tenant la main',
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
    'Faites la chaise dos à dos pendant 20 secondes',
    'Faites 10 sauts à cloche-pied en même temps',
    'Chantez le même refrain pendant 15 secondes',
    'Restez 20 secondes sans bouger ni rire',
    'Tapez-vous dans la main 20 fois sans rater',
    'Dites l\'alphabet, une lettre chacun, en 30 secondes',
    'Marchez 10 pas sur la pointe des pieds, main dans la main',
    'Faites 10 abdominaux en vous tenant les pieds',
    'Imitez le même cri d\'animal pendant 10 secondes',
    'Tournez 5 fois sur vous-mêmes en vous tenant les mains',
    'Tenez-vous 15 secondes sur la pointe des pieds',
    'Applaudissez 20 fois exactement en même temps',
    'Asseyez-vous et relevez-vous 10 fois, dos à dos',
    'Faites 10 sauts en écartant bras et jambes',
    'Dites 5 couleurs chacun votre tour en 10 secondes',
    'Montez les genoux 20 fois en même temps',
    'Restez front contre front 20 secondes sans rire',
    'Dites 3 fois très vite : les chaussettes de l\'archiduchesse',
    'Marchez 10 pas à reculons en vous tenant la main',
    'Faites 5 sauts de grenouille côte à côte',
    'Inventez une poignée de main secrète en 30 secondes',
  ],
  'Action à 3': [
    'Faites 10 sauts exactement en même temps',
    'Faites 10 squats en vous tenant par les épaules',
    'Faites 3 fois la chenille autour de la table',
    'Tenez-vous 20 secondes sur un pied, tous les trois',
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
    'Comptez de 1 à 20, un nombre chacun, sans vous tromper',
    'Applaudissez 15 fois exactement ensemble',
    'Tenez la planche tous les trois pendant 20 secondes',
    'Faites 10 sauts à cloche-pied en ronde',
    'Marchez 10 pas en file, la main sur l\'épaule de devant',
    'Dites l\'alphabet en entier, une lettre chacun, en 30 secondes',
    'Faites la même grimace pendant 10 secondes, tous les trois',
    'Regardez-vous 20 secondes en silence sans rire',
    'Dites 10 animaux chacun votre tour en 20 secondes',
    'Tournez en ronde 5 fois en vous tenant les mains',
    'Faites 10 sauts en écartant bras et jambes, tous ensemble',
    'Montez les genoux 20 fois au même rythme',
    'Faites le même cri d\'animal pendant 10 secondes',
    'Tapez 20 fois des mains en rythme',
    'Asseyez-vous dos à dos et relevez-vous 3 fois sans les mains',
    'Sifflez ensemble pendant 10 secondes sans rire',
    'Dites 5 pays chacun votre tour en 20 secondes',
    'Faites 10 abdominaux en même temps',
    'Restez immobiles 20 secondes pendant que l\'autre équipe vous fait rire',
    'Dites ensemble 3 fois très vite : un chasseur sachant chasser',
    'Faites 5 sauts de grenouille en file indienne',
    'Faites 10 moulinets des bras au même rythme',
    'Tenez-vous 15 secondes sur la pointe des pieds, main dans la main',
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
    'Quelle règle de la maison as-tu déjà enfreinte ?',
    'Quel aliment as-tu déjà mangé en cachette ?',
    'Quelle est la chose la plus bête que tu aies crue ?',
    'Quel surnom gênant as-tu déjà eu ?',
    'Quelle corvée détestes-tu le plus ?',
    'Pourquoi as-tu boudé la dernière fois ?',
    'À qui as-tu menti cette semaine ?',
    "Quelle bêtise as-tu mise sur le dos de quelqu'un d'autre ?",
    'Quel jeu as-tu fait exprès de perdre ?',
    "Qu'est-ce qui te met en colère à tous les coups ?",
    'Quel secret as-tu gardé le plus longtemps ?',
    'De quoi es-tu le plus fier ?',
    'Quel mot as-tu longtemps mal prononcé ?',
    "Qu'as-tu caché pour ne pas te faire gronder ?",
    "Quand as-tu fait semblant d'être malade ?",
    'Quel dessin animé regardes-tu encore en cachette ?',
    'Quelle phrase de tes parents détestes-tu entendre ?',
    'Pour quoi as-tu été puni la dernière fois ?',
    "Quelle promesse n'as-tu pas tenue ?",
    "Qu'as-tu déjà fait semblant de comprendre ?",
    'Quand as-tu eu un fou rire au mauvais moment ?',
    'Quelle est ta plus grosse colère ?',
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
    'Qui de vous deux range le moins sa chambre ?',
    'Qui de vous deux rit le plus fort ?',
    'Qui de vous deux est le plus courageux ?',
    'Qui de vous deux est le plus gourmand ?',
    'Qui de vous deux aide le plus à la maison ?',
    'Qui de vous deux dort le plus tard le week-end ?',
    'Qui de vous deux chante le plus faux ?',
    'Qui de vous deux est le plus têtu ?',
    'Qui de vous deux partage le plus facilement ?',
    'Qui de vous deux raconte les meilleures blagues ?',
    'Qui de vous deux fait le plus de bruit en mangeant ?',
    'Qui de vous deux pose le plus de questions ?',
    'Qui de vous deux garde le mieux son calme ?',
    'Qui de vous deux perd le plus souvent ses affaires ?',
    'Qui de vous deux danse le mieux ?',
    'Qui de vous deux traîne le plus le matin ?',
    'Qui de vous deux est le plus curieux ?',
    'Qui de vous deux écoute le mieux les autres ?',
    'Qui de vous deux fait le plus de grimaces ?',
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
    'Qui de vous trois rit le plus fort ?',
    'Qui de vous trois est le plus gourmand ?',
    'Qui de vous trois chante le plus faux ?',
    'Qui de vous trois aide le plus à la maison ?',
    'Qui de vous trois a la chambre la plus en désordre ?',
    'Qui de vous trois est le plus patient ?',
    'Qui de vous trois raconte les meilleures blagues ?',
    'Qui de vous trois boude le plus longtemps ?',
    'Qui de vous trois est le plus généreux ?',
    'Qui de vous trois se lève le plus tard ?',
    'Qui de vous trois perd le plus souvent ses affaires ?',
    'Qui de vous trois console le mieux les autres ?',
    'Qui de vous trois danse le mieux ?',
    'Qui de vous trois pose le plus de questions ?',
    'Qui de vous trois ment le plus mal ?',
    'Qui de vous trois est le plus curieux ?',
    "Qui de vous trois dit le plus souvent « j'ai faim » ?",
    'Qui de vous trois est le meilleur perdant ?',
    'Qui de vous trois fait le plus de bruit ?',
    'Qui de vous trois se moque le plus des autres ?',
  ],
};
