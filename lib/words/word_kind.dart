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
      'Expression',
    ],
    rule:
        'Chaque mot se fait deviner en le mimant, sans parler : il doit se '
        'jouer avec le corps. Écris-le en français normal, avec ses espaces '
        'et ses accents (« Se cacher », jamais « SeCacher »). Pour le thème '
        'Action du quotidien, un geste de la journée écrit avec un verbe '
        '(« Se brosser les dents », « Faire la vaisselle »), jamais un nom '
        'seul (« Brossage »). Pour le thème Expression, une expression '
        'française connue qui se mime au pied de la lettre (« Tomber dans '
        'les pommes », « Avoir un poil dans la main »), jamais inventée : '
        'dans le doute, choisis-en une autre. Pas d\'article devant un nom '
        '(« Parapluie », jamais « Un parapluie »).',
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
        'chiffres : il doit se dessiner en une minute. Pour le thème Lieu, '
        'un lieu que tout le monde reconnaît sur un dessin (« Plage », '
        '« Ferme »), jamais une ville. Pour le thème Expression, une '
        'expression française connue qui se dessine au pied de la lettre '
        '(« Il pleut des cordes », « Avoir la tête dans les nuages »), jamais '
        'inventée : dans le doute, choisis-en une autre. Pas d\'article '
        'devant un nom (« Parapluie », jamais « Un parapluie »).',
  ),
  forbidden(
    count: 12,
    temperature: 0.4,
    usesForbidden: true,
    themes: ['Animal', 'Objet', 'Nourriture', 'Lieu', 'Métier', 'Loisir'],
    rule:
        "C'est un Tabou : un joueur fait deviner le mot à l'oral sans dire 5 "
        'mots interdits. Les mots interdits rendent le jeu difficile : ce '
        'sont les 5 mots que tout le monde dirait en premier pour faire '
        'deviner le mot, du plus évident au moins évident. Pour les trouver, '
        'imagine 10 personnes qui expliquent le mot en une phrase et garde '
        'les mots qui reviennent le plus. Le premier est celui que personne '
        "n'oublierait : « Dents » pour Dentiste, « Feu » pour Pompier, "
        '« Eau » pour Bouteille, « Trompe » pour Éléphant. Chaque mot '
        "interdit est un mot simple de la vie de tous les jours, qu'un enfant "
        'de 8 ans dit souvent : un nom, un verbe ou un adjectif. Interdits : '
        'les mots savants ou rares (Pachyderme, Écholocation, Anesthésie), '
        'les mots vagues (Garde, Flanc, Remplissage), le langage bébé '
        '(Dodo), le mot lui-même et les mots de sa famille. Par exemple pour '
        '« Parapluie » : Pluie, Ouvrir, Mouillé, Protéger, Météo ; pour '
        '« Boulanger » : Pain, Baguette, Croissant, Four, Matin.',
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
        'connaissent en France. Chaque nom est connu d\'un enfant de 8 ans : '
        'pour le thème Personnage célèbre, une personne réelle ou une figure '
        'dont parlent les enfants (Napoléon, Zidane, le Père Noël), jamais '
        'une actrice, un peintre ou une créatrice que seuls les adultes '
        'connaissent. Le thème Héros d\'histoire veut un héros de conte, de '
        'livre, de film ou de dessin animé (Pinocchio, Astérix, Harry Potter), '
        'jamais une personne réelle. Un même nom ne sert qu\'une fois.',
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
        'sont deux choses différentes de la même famille, que tout enfant de '
        '8 ans connaît et sait distinguer : ils partagent beaucoup d\'indices '
        '(« on s\'y baigne ») mais un indice précis les sépare (« il y a des '
        'vagues »). Bonnes paires : « Plage » et « Piscine », « Crêpe » et '
        '« Gaufre », « Guitare » et « Violon », « Avion » et « Hélicoptère ». '
        'Mauvaises paires, à ne jamais écrire : deux noms de la même chose '
        '(« Pompier » et « Sapeur », « Forêt » et « Bois », « Téléphone » et '
        '« Smartphone »), une catégorie et un de ses membres (« Oiseau » et '
        '« Aigle », « Fromage » et « Camembert »), deux choses que seul un '
        'adulte distingue (« Souris » et « Mulot », « Professeur » et '
        '« Instituteur »), deux choses sans lien (« Parapluie » et '
        '« Mouchoir »), ni alcool. Avant de répondre, relis chaque paire avec '
        'ces règles et remplace celle qui en enfreint une.',
  ),
  oneWord(
    count: 18,
    themes: [
      'Animal',
      'Objet',
      'Nourriture',
      'Lieu',
      'Métier',
      'Nature',
      'Loisir',
    ],
    rule:
        'Un joueur fait deviner le mot à son coéquipier avec un seul mot '
        "d'indice à la fois : chaque mot est un seul nom commun très connu, "
        'sans espace, qui fait penser à beaucoup d\'autres mots simples '
        '(« Plage » : sable, mer, vacances).',
  ),
  riddle(
    // Each card has three sentences: more would not fit in the answer.
    count: 9,
    temperature: 0.6,
    usesForbidden: true,
    themes: [
      'Personnage historique',
      'Savant ou inventeur',
      'Artiste ou écrivain',
      'Pays',
      'Monument',
      'Espace',
      'Animal',
      'Nature et géographie',
      'Sport',
      'Invention ou objet célèbre',
    ],
    rule:
        "C'est un jeu de devinettes en famille, de 8 à 80 ans : une voix lit "
        '3 indices, du plus difficile au plus facile, et les équipes crient la '
        'réponse. La réponse est connue d\'un enfant de 10 ans : un nom vu à '
        "l'école, dans les livres ou à la télévision, jamais un nom de "
        'spécialiste. Le mot est la réponse en français, avec son article si '
        'c\'est un nom commun ou un lieu (« La tour Eiffel », « Le guépard », '
        '« Le Nil », « Le téléphone ») et le nom le plus connu pour une '
        'personne (« Napoléon », « Léonard de Vinci »), facile à dire à voix '
        'haute. Écris dans la liste forbidden les 3 indices. '
        'Chaque indice est une phrase courte et claire, de 10 mots environ et '
        '60 caractères au plus, comprise du premier coup par un enfant de 8 '
        'ans : un seul fait, un sujet, un verbe, un complément, avec les mots '
        'de tous les jours. La réponse parle à la première personne, et le '
        'verbe est conjugué avec « je » : « Je suis », « J\'ai », « Je vis », '
        '« Je cours ». Jamais « Je se joue » ni « Je se trouve » : écris « On '
        'me joue avec un ballon » ou « Je suis en Chine ». Ni guillemets, ni '
        'date ou nombre écrit en lettres, ni mot savant (radioactivité, '
        'superficie, emblématique, principalement). '
        'Chaque indice est un fait vrai, que tu es certain de connaître, '
        'jamais une habitude inventée (« On me voit souvent avec… ») ni une '
        'définition vague (« Je suis connu pour mes travaux »), ni la date ou '
        'le lieu de naissance, ni un fait qui change avec les années (club, '
        'nombre de titres, record actuel), ni « le seul » ou « le premier » '
        'sauf si tout le monde le sait. Pour le thème Sport, la réponse '
        'est un sport ou une grande compétition, jamais un sportif. Dans le '
        'doute sur un fait, choisis-en un autre. '
        'Les 3 indices disent 3 faits différents, du moins connu au plus '
        'connu : le premier est un fait surprenant qui ne donne pas la '
        'réponse à lui seul, le deuxième resserre, le troisième donne le fait '
        'que tout enfant connaît (la Joconde pour Léonard de Vinci). Aucun '
        'indice ne répète un autre ni ne contient la réponse ou un mot de sa '
        'famille. Avant de répondre, relis chaque indice comme un professeur '
        'qui corrige : le fait est-il exact, sans confusion avec une autre '
        'réponse (le sens d\'un fleuve, un âge, un objet qui appartient à un '
        'autre personnage) ? La phrase reste-t-elle à la première personne '
        '(« mon », jamais « son ») et en français (jamais un nom anglais) ? '
        'Un indice faux, douteux ou mal écrit se remplace par un fait sûr. '
        'Par '
        'exemple pour « Le Mont-Saint-Michel » : « Je suis en Normandie, tout '
        'près de la Bretagne », « La mer m\'entoure à marée haute », « Une '
        'abbaye se dresse à mon sommet » ; pour « Jules Verne » : « J\'ai '
        'imaginé un voyage vers la Lune bien avant les fusées », « Je suis né '
        'à Nantes », « J\'ai écrit Le Tour du monde en quatre-vingts jours » ; '
        'pour '
        '« Le Titanic » : « On disait que je ne pouvais pas couler », « Mon '
        'premier voyage, en 1912, a été le dernier », « J\'ai coulé après '
        'avoir heurté un iceberg ».',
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
