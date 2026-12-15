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
    themes: ['Animal', 'Objet', 'Nourriture', 'Lieu', 'Métier', 'Loisir'],
    rule:
        "Chaque mot se fait deviner à l'oral sans dire 5 mots interdits : "
        'donne les 5 mots que tout le monde dirait en premier, le plus '
        'évident au début, sans répéter le mot lui-même ni un mot de sa '
        'famille.',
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
  );

  const WordKind({
    required this.count,
    required this.themes,
    required this.rule,
  });

  /// Words in one request.
  final int count;
  final List<String> themes;
  final String rule;
}
