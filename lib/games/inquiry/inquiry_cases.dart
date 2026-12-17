/// What a suspect did, said in the three ways the game needs.
enum TraitKind {
  place(
    label: 'Lieu',
    you: 'Tu étais',
    they: 'était',
    question: 'Chacun dit où il était.',
    details: [
      'dans la cuisine',
      'dans le jardin',
      'dans le salon',
      'dans le garage',
      'au grenier',
    ],
  ),
  hands(
    label: 'Mains',
    you: 'Tu avais',
    they: 'avait',
    question: 'Chacun dit ce qu\'il avait sur les mains.',
    details: [
      'de la farine sur les mains',
      'de la terre sur les mains',
      'de la peinture sur les mains',
      'du chocolat sur les mains',
      'de l\'encre sur les mains',
    ],
  ),
  clothes(
    label: 'Tenue',
    you: 'Tu portais',
    they: 'portait',
    question: 'Chacun dit ce qu\'il portait.',
    details: [
      'un chapeau',
      'une écharpe',
      'des bottes',
      'un pyjama',
      'des lunettes de soleil',
    ],
  );

  const TraitKind({
    required this.label,
    required this.you,
    required this.they,
    required this.question,
    required this.details,
  });

  final String label;
  final String you;
  final String they;

  /// What the players tell once this clue is known.
  final String question;
  final List<String> details;
}

/// The mystery, when the AI gives none.
const inquiryCases = [
  'Qui a mangé le gâteau d\'anniversaire de mamie ?',
  'Qui a caché toutes les chaussettes de la maison ?',
  'Qui a fini le pot de pâte à tartiner ?',
  'Qui a dessiné une moustache sur la photo de papi ?',
  'Qui a mis du sel dans le sucrier ?',
  'Qui a volé la télécommande du salon ?',
  'Qui a laissé entrer une poule dans la maison ?',
  'Qui a déballé les cadeaux avant Noël ?',
  'Qui a mangé le nez en carotte du bonhomme de neige ?',
  'Qui a repeint le chat en bleu ?',
  'Qui a cassé le vase préféré de mamie ?',
  'Qui a croqué dans tous les chocolats de la boîte ?',
  'Qui a réglé tous les réveils sur 4 heures du matin ?',
  'Qui a fait disparaître les clés de la voiture ?',
  'Qui a rempli la baignoire de petits pois ?',
  'Qui a échangé les étiquettes de toutes les confitures ?',
];
