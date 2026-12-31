import 'dart:math';

enum ChallengeKind {
  action('Action'),
  truth('Vérité');

  const ChallengeKind(this.label);

  final String label;
}

/// The cards of a kind: for a player alone, or for a team of several.
typedef Deck = ({List<String> alone, List<String> team});

/// A card of the goose game.
class Challenge {
  const Challenge(
    this.kind,
    this.text, {
    required this.together,
    this.level = 1,
  });

  final ChallengeKind kind;
  final String text;

  /// For a team of several players, not for a player alone.
  final bool together;

  /// From 1 to 3: the end of the race is harder.
  final int level;

  /// How far a failed card sends the pawn back.
  int get penalty => level + 2;

  /// The same card, harder.
  Challenge atLevel(int level) => Challenge(
    kind,
    kind == ChallengeKind.action ? harden(text, level) : text,
    together: together,
    level: level,
  );

  /// How the card is played, when the card alone does not say it.
  String? get rule => switch ((kind, together)) {
    (ChallengeKind.action, _) => null,
    (ChallengeKind.truth, true) =>
      "Comptez jusqu'à 3 et montrez quelqu'un : tous le même, c'est réussi.",
    (ChallengeKind.truth, false) =>
      "Réponds. L'autre équipe te croit : c'est réussi.",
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
    // More would make a child fall.
    _ when RegExp('sur (toi|vous)-même').hasMatch(action) => 5,
    _ when RegExp(r'\btours?\b').hasMatch(action) => 10,
    _ when action.contains('pompes') => 20,
    _ when RegExp('poirier|planche|chaise').hasMatch(action) => 30,
    _ when action.contains('seconde') => 45,
    _ => 30,
  };
  final raised = value * (level + 1) / 2;
  // Round numbers only: nobody counts 23 seconds.
  final round = raised < 10 ? raised.round() : (raised / 5).round() * 5;
  final harder = max(value, min(most, round));
  return action.replaceRange(number.start, number.end, '$harder');
}

/// All the cards of the game, written by hand: the AI wrote the same few
/// cards again and again. A team card works for 2 players or for 5.
const challengeBank = <ChallengeKind, Deck>{
  ChallengeKind.action: (
    alone: [
      'Fais 20 sauts',
      'Fais 10 pompes',
      'Fais 10 squats',
      'Fais le poirier contre un mur pendant 20 secondes',
      'Tiens-toi 30 secondes sur un pied',
      'Cours sur place pendant 20 secondes',
      'Fais le tour de la pièce 2 fois à cloche-pied',
      'Boxe dans le vide pendant 20 secondes',
      'Cours 3 fois autour de la table',
      'Touche tes pieds 10 fois sans plier les genoux',
      'Dis 5 prénoms qui commencent par M en 10 secondes',
      'Fais la chaise contre un mur pendant 20 secondes',
      'Dis 3 fois très vite : un chasseur sachant chasser',
      'Fais 20 petits sauts, comme à la corde',
      'Danse sans musique pendant 20 secondes',
      'Tiens la planche pendant 20 secondes',
      'Fais 10 sauts en écartant les bras et les jambes',
      'Ne bouge plus du tout pendant 20 secondes',
      'Monte les genoux 20 fois très vite',
      "Récite l'alphabet en 15 secondes",
      'Compte de 30 à 0 sans te tromper',
      'Dis 5 fruits en 10 secondes',
      'Dis 5 pays en 10 secondes',
      'Tourne 5 fois sur toi-même, puis marche droit',
      'Fais 10 moulinets avec les bras',
      'Fais 10 talons-fesses',
      'Fais 5 sauts de grenouille',
      'Saute 10 fois par-dessus un coussin',
      "Garde ton sérieux 20 secondes pendant que l'autre équipe te fait rire",
      'Marche 10 pas sur la pointe des pieds',
      'Marche 10 pas à reculons',
      'Fais 15 sauts à cloche-pied',
      'Lève une jambe tendue pendant 20 secondes',
      'Fais 10 abdominaux',
      "Chante le refrain d'une chanson pendant 15 secondes",
      'Reste en position accroupie pendant 20 secondes',
      'Fais 10 pas chassés de chaque côté',
      'Traverse la pièce 2 fois à quatre pattes',
      'Tiens-toi 15 secondes sur la pointe des pieds',
      "Saute 10 fois les bras en l'air",
    ],
    team: [
      'Faites tous 20 sauts',
      'Faites tous 10 pompes',
      'Faites tous 10 squats en même temps',
      'Tenez-vous tous 30 secondes sur un pied',
      'Courez tous sur place pendant 20 secondes',
      'Faites tous 2 fois le tour de la table à cloche-pied',
      'Boxez tous dans le vide pendant 20 secondes',
      "Faites tous 10 sauts en tournant d'un quart de tour",
      'Touchez tous vos pieds 10 fois sans plier les genoux',
      'Dites 10 prénoms en M, chacun votre tour, en 20 secondes',
      'Faites tous la chaise contre un mur pendant 20 secondes',
      'Dites ensemble 3 fois très vite : un chasseur sachant chasser',
      'Faites tous 20 petits sauts, comme à la corde',
      'Dansez tous sans musique pendant 20 secondes',
      'Tenez tous la planche pendant 20 secondes',
      'Faites tous 10 sauts en écartant bras et jambes',
      'Ne bougez plus du tout pendant 20 secondes',
      'Montez tous les genoux 20 fois au même rythme',
      "Dites l'alphabet, une lettre chacun votre tour, en 30 secondes",
      'Comptez de 20 à 0, un nombre chacun votre tour, sans erreur',
      'Dites 10 fruits, chacun votre tour, en 20 secondes',
      'Dites 10 pays, chacun votre tour, en 20 secondes',
      'Dites 10 animaux, chacun votre tour, en 20 secondes',
      'Sautez tous 10 fois par-dessus un coussin',
      'Faites tous 10 moulinets avec les bras',
      'Faites tous 5 pas de géant, puis revenez à cloche-pied',
      'Faites tous 5 sauts de grenouille',
      "Restez immobiles 20 secondes pendant que l'autre équipe vous fait rire",
      'Marchez tous 10 pas sur la pointe des pieds',
      'Marchez tous 10 pas à reculons, main dans la main',
      'Faites tous 15 sauts à cloche-pied',
      'Levez tous une jambe tendue pendant 20 secondes',
      'Faites tous 10 abdominaux',
      'Chantez le même refrain ensemble pendant 15 secondes',
      'Faites tous 10 petits sauts à pieds joints, de gauche à droite',
      'Faites tous 10 pas chassés de chaque côté',
      'Traversez tous la pièce 2 fois à quatre pattes',
      'Tenez-vous tous 15 secondes sur la pointe des pieds',
      'Faites 10 sauts en vous tenant tous la main',
      'Regardez-vous 20 secondes dans les yeux sans rire',
      'Tenez-vous 20 secondes sur un pied en vous tenant la main',
      'Faites 2 fois la chenille autour de la table',
      'Restez 30 secondes sans rire ni parler',
      "Marchez 10 pas en file, la main sur l'épaule de devant",
      'Tournez en ronde 5 fois en vous tenant les mains',
      'Asseyez-vous et relevez-vous 10 fois au même rythme',
      'Faites tous 5 pompes au même rythme',
      'Faites tous 10 talons-fesses',
      'Courez tous 3 fois autour de la table',
      "Gardez tous les bras en l'air pendant 30 secondes",
      'Faites tous 10 squats en vous tenant par les épaules',
      'Rangez-vous du plus petit au plus grand en 10 secondes',
      'Rangez-vous du plus jeune au plus âgé en 10 secondes, sans parler',
      'Sautez tous 10 fois en levant les genoux',
      'Dansez tous la même danse pendant 20 secondes',
      'Faites 10 sauts exactement en même temps',
      'Marchez tous 10 pas en canard, accroupis',
      'Tournez tous 5 fois sur vous-mêmes, puis marchez droit',
      "Sautez tous 10 fois les bras en l'air",
      'Restez tous accroupis pendant 20 secondes',
    ],
  ),
  ChallengeKind.truth: (
    alone: [
      'Quel est ton plus grand défaut ?',
      "Qu'as-tu fait récemment en cachette ?",
      'Quel est ton dernier mensonge ?',
      'Quelle est ta plus grosse bêtise ?',
      'De quoi as-tu peur sans oser le dire ?',
      "Quelle est ta plus grande honte à l'école ou au travail ?",
      'Combien de fois par jour regardes-tu ton téléphone ?',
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
      "Que fais-tu vraiment quand tu dis « j'arrive » ?",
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
      "Quelle chanson chantes-tu quand personne ne t'entend ?",
    ],
    team: [
      'Qui de votre équipe ment le mieux ?',
      'Qui de votre équipe est le plus drôle ?',
      'Qui de votre équipe est le plus généreux ?',
      'Qui de votre équipe console le mieux les autres ?',
      'Qui de votre équipe se fâche le moins vite ?',
      'Qui de votre équipe pardonne le plus vite ?',
      'Qui de votre équipe avoue le moins facilement ses torts ?',
      'Qui de votre équipe est le plus mauvais perdant ?',
      'Qui de votre équipe boude le plus longtemps ?',
      'Qui de votre équipe mange des bonbons en cachette ?',
      'Qui de votre équipe parle le plus fort au téléphone ?',
      'Qui de votre équipe fait semblant de ne pas entendre ?',
      'Qui de votre équipe a fait la plus grosse bêtise ?',
      "Qui de votre équipe dit « j'arrive » et n'arrive jamais ?",
      'Qui de votre équipe ouvre le frigo le plus souvent ?',
      'Qui de votre équipe a le plus peur des araignées ?',
      'Qui de votre équipe garde le moins bien un secret ?',
      'Qui de votre équipe laisse le plus traîner ses chaussettes ?',
      "Qui de votre équipe s'endort le premier devant un film ?",
      'Qui de votre équipe oublie le plus souvent de dire merci ?',
      'Qui de votre équipe a la chambre la plus en désordre ?',
      'Qui de votre équipe rit le plus fort ?',
      'Qui de votre équipe est le plus courageux ?',
      'Qui de votre équipe est le plus gourmand ?',
      'Qui de votre équipe aide le plus à la maison ?',
      'Qui de votre équipe se lève le plus tard le week-end ?',
      'Qui de votre équipe chante le plus faux ?',
      'Qui de votre équipe est le plus têtu ?',
      'Qui de votre équipe partage le plus facilement ?',
      'Qui de votre équipe raconte les meilleures blagues ?',
      'Qui de votre équipe fait le plus de bruit en mangeant ?',
      'Qui de votre équipe pose le plus de questions ?',
      'Qui de votre équipe garde le mieux son calme ?',
      'Qui de votre équipe perd le plus souvent ses affaires ?',
      'Qui de votre équipe danse le mieux ?',
      'Qui de votre équipe traîne le plus le matin ?',
      'Qui de votre équipe est le plus curieux ?',
      'Qui de votre équipe écoute le mieux les autres ?',
      'Qui de votre équipe fait le plus de grimaces ?',
      'Qui de votre équipe donne les meilleurs conseils ?',
      'Qui de votre équipe met le plus de temps à choisir un film ?',
      'Qui de votre équipe panique le plus vite ?',
      'Qui de votre équipe triche le plus aux jeux ?',
      'Qui de votre équipe a le plus mauvais caractère le matin ?',
      'Qui de votre équipe évite le plus la vaisselle ?',
      'Qui de votre équipe se vexe le plus vite ?',
      'Qui de votre équipe finit les gâteaux et range la boîte vide ?',
      'Qui de votre équipe exagère le plus ses histoires ?',
      'Qui de votre équipe coupe le plus la parole ?',
      'Qui de votre équipe regarde le plus son téléphone ?',
      'Qui de votre équipe prend la plus grosse part de gâteau ?',
      'Qui de votre équipe est toujours en retard ?',
      'Qui de votre équipe reste le plus longtemps dans la salle de bains ?',
      'Qui de votre équipe veut toujours avoir raison ?',
      'Qui de votre équipe est le plus patient ?',
      "Qui de votre équipe dit le plus souvent « j'ai faim » ?",
      'Qui de votre équipe raconte toujours la même histoire ?',
    ],
  ),
};
