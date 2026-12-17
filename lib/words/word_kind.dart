import 'secret_word.dart';

/// The words a game needs. [rule] is for the AI that writes them.
enum WordKind {
  mime(
    count: 18,
    themes: [
      'Animal',
      'Objet',
      'Métier',
      'Sport',
      'Action du quotidien',
      'Émotion',
      'Personnage célèbre',
      'Expression',
    ],
    rule:
        'Chaque mot se fait deviner en le mimant, sans parler : il doit se '
        'jouer avec le corps.',
  ),
  drawing(
    count: 18,
    themes: [
      'Animal',
      'Objet',
      'Nourriture',
      'Lieu',
      'Véhicule',
      'Nature',
      'Expression',
    ],
    rule:
        'Chaque mot se fait deviner en le dessinant, sans lettres ni '
        'chiffres : il doit se dessiner en une minute.',
  ),
  forbidden(
    count: 12,
    usesForbidden: true,
    themes: ['Animal', 'Objet', 'Nourriture', 'Lieu', 'Métier', 'Loisir'],
    rule:
        "Chaque mot se fait deviner à l'oral sans dire 5 mots interdits : "
        'donne les 5 mots que tout le monde dirait en premier, le plus '
        'évident au début, sans répéter le mot lui-même ni un mot de sa '
        'famille.',
  ),
  forehead(
    count: 18,
    themes: [
      'Animal',
      'Métier',
      'Personnage célèbre',
      "Héros d'histoire",
      'Objet',
      'Nourriture',
    ],
    rule:
        'Un joueur porte le mot sur son front sans le voir, et le trouve en une '
        'minute avec des questions auxquelles on répond par oui ou par non : '
        'des mots de 1 à 3 mots, précis et très connus, que petits et grands '
        'connaissent en France.',
  ),
  hangman(
    count: 18,
    themes: [
      'Animal',
      'Objet',
      'Nourriture',
      'Lieu',
      'Métier',
      'Sport',
      'Véhicule',
      'Nature',
      'Vêtement',
    ],
    rule:
        'Chaque mot se devine lettre par lettre au pendu : un seul nom '
        'commun au singulier, de 5 à 12 lettres, jamais un nom propre.',
  ),
  actionOrTruth(
    // More sentences would not fit in the answer of the free plan.
    count: 12,
    themesAsked: 6,
    temperature: 0.6,
    themes: [
      'Action à 1',
      'Action à 2',
      'Action à 3',
      'Vérité à 1',
      'Vérité à 2',
      'Vérité à 3',
    ],
    rule:
        "Ce sont les cartes d'un action ou vérité pour rire en famille : ici "
        'un « mot » est une phrase de 70 caractères au plus, comprise en 3 '
        'secondes par un enfant de 7 ans. Le nombre du thème est le nombre de '
        'joueurs : « tu » pour 1, « vous » pour 2 ou 3. '
        'Écris comme un parent parle à voix haute : des phrases simples, '
        'avec le verbe juste et un geste clair. Jamais « Faites 15 secondes de… » '
        '(écris « Tenez la planche pendant 15 secondes ») ni « a le plus '
        'de… » (écris un vrai verbe : « Qui de vous deux boude le plus '
        'longtemps ? »). '
        'Une action est un défi simple et concret, comme dans une cour de '
        "récré : à l'impératif, une seule consigne, avec un nombre ou une "
        'durée en chiffres que les autres peuvent compter. Par exemple '
        '« Fais 20 sauts », « Fais 10 pompes », « Fais le poirier '
        'contre un mur pendant 20 secondes », « Tiens 30 secondes sur un '
        'pied ». À 2 ou 3, tous font le même défi ensemble : « Faites 10 '
        'squats en vous tenant la main ». Varie : sport, équilibre, voix, '
        'grimace, vitesse, immobilité. Un enfant de 7 ans y arrive : 20 '
        'répétitions ou 30 secondes au plus, dans un salon, sans matériel. '
        'Interdit dans une action : les comparaisons (« comme un '
        "kangourou »), les choses imaginaires, des rôles différents (« l'un "
        "… l'autre »), les acrobaties (pyramide, roue, saut en "
        "arrière, porter quelqu'un). "
        'Une vérité est un aveu sur la vraie vie du joueur, un peu culotté '
        'mais jamais humiliant : défauts, bêtises, petits mensonges, hontes '
        'drôles, secrets, disputes, manies. Ni amour, ni argent, ni corps, ni '
        'santé. Elle finit par « ? ». Interdit dans une vérité : le '
        'conditionnel, « si tu », les suppositions et les goûts banals '
        '(couleur, plat, animal préféré). À 1, par exemple « Quel est ton '
        "plus grand défaut ? », « Qu'as-tu fait récemment en cachette ? », "
        '« Quel est ton dernier mensonge ? ». À 2 ou 3, tous se dénoncent en '
        'même temps : elle commence par « Qui de vous deux » ou « Qui de vous '
        'trois », et désigne une seule personne avec « le plus », « le '
        'moins » ou « le mieux », jamais « a déjà ». Elle compare leur '
        'caractère, pas l\'école ni les vêtements : colère, patience, mauvaise '
        'foi, jalousie, courage, orgueil, rancune, paresse. Le modèle parfait '
        'est « Qui de vous deux se fâche le moins rapidement ? ». Une sur '
        'deux est un compliment : « Qui de vous deux est le plus drôle ? ». '
        'Varie les verbes.',
  ),
  impostor(
    count: 18,
    usesForbidden: true,
    themes: ['Animal', 'Objet', 'Nourriture', 'Lieu', 'Métier', 'Loisir'],
    rule:
        "C'est le jeu de l'imposteur : le groupe reçoit un mot, l'imposteur "
        'reçoit un mot proche, et chacun donne un indice sur le sien. Écris '
        'dans la liste forbidden un seul mot : le mot proche. Les deux mots '
        'sont du même genre et partagent beaucoup d\'indices sans être des '
        'synonymes ni un exemple l\'un de l\'autre (jamais « Fromage » et '
        '« Camembert »), comme « Plage » et « Piscine » ou « Crêpe » et « Gaufre ».',
  ),
  inquiry(
    count: 12,
    temperature: 0.8,
    themes: ['Gourmandise', 'Disparition', 'Bêtise', 'Farce'],
    rule:
        "Ce sont les mystères d'un jeu d'enquête en famille : ici un « mot » "
        'est une question de 70 caractères au plus, qui commence par « Qui a » '
        'et finit par « ? ». Elle raconte une bêtise drôle faite à la maison, '
        "jamais un vrai crime, sans nommer de suspect ni de lieu. Par exemple "
        "« Qui a mangé le gâteau d'anniversaire de mamie ? » ou « Qui a mis "
        'du sel dans le sucrier ? ».',
  );

  const WordKind({
    required this.count,
    required this.themes,
    required this.rule,
    this.themesAsked = 3,
    this.temperature = 1,
    this.usesForbidden = false,
  });

  /// Words in one request.
  final int count;
  final List<String> themes;

  /// Themes in one request. A few at a time: the words are more varied.
  final int themesAsked;

  /// Lower for whole sentences: at 1, some of them make no sense.
  final double temperature;

  /// True when each word comes with others, see [SecretWord.forbidden].
  final bool usesForbidden;
  final String rule;
}
