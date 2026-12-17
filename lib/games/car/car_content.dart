/// An answer and its three clues, the hardest first.
///
/// Written by hand: the AI gave false or clumsy clues.
const Map<String, List<String>> riddles = {
  'Le parapluie': [
    'Je suis content quand il fait gris',
    'On m\'oublie souvent dans le bus',
    'Je m\'ouvre quand il pleut',
  ],
  'L\'escargot': [
    'Je ne suis jamais pressé',
    'J\'ai deux paires de cornes',
    'Je porte ma maison sur mon dos',
  ],
  'La lune': [
    'Je change de forme tous les soirs',
    'Des hommes ont marché sur moi',
    'Je brille la nuit dans le ciel',
  ],
  'Le réveil': [
    'On me déteste le matin',
    'Je connais l\'heure par cœur',
    'Je sonne pour te sortir du lit',
  ],
  'Le miroir': [
    'Je dis toujours la vérité',
    'Si tu me fais une grimace, je te la rends',
    'Tu te regardes dans moi',
  ],
  'La girafe': [
    'Je dors debout et très peu',
    'J\'ai des taches',
    'J\'ai le plus long cou du monde',
  ],
  'Le savon': [
    'Plus je travaille, plus je rétrécis',
    'Je glisse des mains',
    'Je mousse sous la douche',
  ],
  'L\'ombre': [
    'Je te suis partout sans faire de bruit',
    'Je disparais dans le noir',
    'Le soleil me dessine par terre',
  ],
  'Le feu rouge': [
    'J\'ai trois yeux',
    'Je ne ferme jamais, même la nuit',
    'J\'arrête les voitures',
  ],
  'La tour Eiffel': [
    'Je suis toute en fer',
    'Je suis plus grande en été qu\'en hiver',
    'On me visite à Paris',
  ],
  'L\'abeille': [
    'Je danse pour parler à mes sœurs',
    'Je travaille de fleur en fleur',
    'Je fabrique du miel',
  ],
  'La pomme de terre': [
    'Je pousse dans le noir',
    'On m\'épluche souvent',
    'Je deviens une frite',
  ],
  'Le livre': [
    'J\'ai un dos mais pas de ventre',
    'J\'ai des feuilles mais je ne suis pas un arbre',
    'Tu me lis le soir',
  ],
  'Le kangourou': [
    'Je ne sais pas marcher à reculons',
    'J\'habite en Australie',
    'Je porte mon bébé dans ma poche',
  ],
  'La neige': [
    'Je tombe sans me faire mal',
    'Je rends tout silencieux',
    'On fait un bonhomme avec moi',
  ],
  'L\'arc-en-ciel': [
    'On ne peut jamais me toucher',
    'Il me faut du soleil et de la pluie',
    'J\'ai sept couleurs',
  ],
  'Le dentiste': [
    'On ne peut pas me répondre quand je pose une question',
    'J\'ai un grand fauteuil',
    'Je soigne les dents',
  ],
  'Le fromage': [
    'Je sens parfois très fort',
    'Je viens du lait',
    'La souris m\'adore',
  ],
  'La chauve-souris': [
    'Je vois avec mes oreilles',
    'Je sors la nuit',
    'Je dors la tête en bas',
  ],
  'Le vélo': [
    'Je tiens debout seulement quand j\'avance',
    'J\'ai une chaîne mais je ne suis pas un bijou',
    'J\'ai deux roues et des pédales',
  ],
  'Le pingouin': [
    'Je suis un oiseau qui nage très bien',
    'J\'aime le froid',
    'On dirait que je porte un costume noir et blanc',
  ],
  'La brosse à dents': [
    'J\'ai des poils mais je ne suis pas un animal',
    'Je visite ta bouche',
    'J\'aime le dentifrice',
  ],
  'L\'œuf': [
    'Il faut me casser pour se servir de moi',
    'J\'ai du blanc et du jaune',
    'La poule me pond',
  ],
  'Le facteur': [
    'Les chiens m\'attendent tous les matins',
    'Je connais toutes les adresses',
    'J\'apporte le courrier',
  ],
  'Le caméléon': [
    'Mes yeux regardent dans deux directions à la fois',
    'J\'ai une très longue langue',
    'Je change de couleur',
  ],
  'La montre': [
    'J\'ai des aiguilles mais je ne couds pas',
    'Je fais le tour du poignet',
    'Je donne l\'heure',
  ],
  'L\'avion': [
    'J\'ai des ailes mais pas de plumes',
    'Je traverse l\'océan en quelques heures',
    'Je décolle de l\'aéroport',
  ],
  'La tortue': [
    'Je peux vivre plus longtemps que toi',
    'J\'ai battu le lièvre à la course',
    'Je rentre la tête dans ma carapace',
  ],
  'Le coq': [
    'Je suis l\'emblème de la France',
    'Je porte une crête',
    'Je chante au lever du jour',
  ],
  'La baleine': [
    'Je vis dans l\'eau mais je respire de l\'air',
    'Je suis le plus gros animal du monde',
    'Je souffle un grand jet d\'eau',
  ],
  'Le clown': [
    'Je tombe souvent, et je le fais exprès',
    'J\'ai de très grandes chaussures',
    'J\'ai un nez rouge',
  ],
  'L\'oignon': [
    'J\'ai plusieurs peaux',
    'On me met dans la soupe et dans la pizza',
    'Je fais pleurer celui qui me coupe',
  ],
  'Le squelette': [
    'Tout le monde en a un, mais on ne le voit pas',
    'Je fais peur à Halloween',
    'Je suis fait d\'os',
  ],
  'Le panda': [
    'Je passe ma journée à manger',
    'Je viens de Chine et j\'adore le bambou',
    'Je suis un ours noir et blanc',
  ],
  'Le père Noël': [
    'Je ne travaille vraiment qu\'une nuit par an',
    'Je passe par la cheminée',
    'J\'apporte les cadeaux',
  ],
  'Le volcan': [
    'Je peux dormir pendant mille ans',
    'Je suis une montagne qui se met en colère',
    'Je crache de la lave',
  ],
};

final List<MapEntry<String, List<String>>> riddleBank = [...riddles.entries];

/// Questions that call for a yes or a no.
const yesNoQuestions = [
  'Tu es prêt ?',
  'Tu as bien dormi cette nuit ?',
  'Tu es sûr ?',
  'Tu aimes le chocolat ?',
  'Tu as déjà vu un éléphant ?',
  'Tu ranges ta chambre tous les jours ?',
  'Vraiment ?',
  'Tu as faim ?',
  'Il fait chaud ici, non ?',
  'Tu sais nager ?',
  'Tu ronfles la nuit ?',
  'Tu as déjà menti ?',
  'C\'est difficile, ce jeu ?',
  'Tu réfléchis avant de répondre ?',
  'Tu aimes les épinards ?',
  'On arrive bientôt ?',
  'Tu as peur des araignées ?',
  'Tu chantes sous la douche ?',
  'Tu viens de dire oui, là ?',
  'Tu as compris la question ?',
  'La mer est salée ?',
  'Tu manges des glaces en hiver ?',
  'Tu as triché ?',
  'Tu veux que j\'arrête ?',
  'Tu es le plus drôle de la voiture ?',
  'Tu sais faire une grimace ?',
  'Tu as une chaussette trouée ?',
  'Les poules ont des dents ?',
  'Tu parles en dormant ?',
  'Tu crois que tu vas gagner ?',
];

const storyStarts = [
  'Ce matin-là, la voiture a refusé d\'aller à l\'école et elle a pris la '
      'direction de la mer.',
  'Il était une fois un dragon qui avait peur du feu.',
  'En ouvrant le frigo, Léon a trouvé un pingouin qui lisait le journal.',
  'Un soir, tous les doudous de la ville ont disparu en même temps.',
  'La maîtresse a posé son sac, et le sac s\'est mis à parler.',
  'Au fond du jardin, il y avait une porte que personne n\'avait jamais vue.',
  'Le roi avait perdu sa couronne dans un bol de soupe.',
  'Ce jour-là, il s\'est mis à pleuvoir des crêpes.',
];

/// What the next player must put in the story.
const storySurprises = [
  'une girafe',
  'un trampoline',
  'une odeur bizarre',
  'un pirate',
  'une tempête de neige',
  'un chewing-gum géant',
  'ta grand-mère',
  'un robot cassé',
  'une fusée',
  'un fantôme timide',
  'une chaussure magique',
  'un concours de grimaces',
  'un crocodile très poli',
  'une clé rouillée',
  'un château de sable',
  'un secret',
  'une poule en colère',
  'un tunnel',
  'un magicien maladroit',
  'un énorme bruit',
];
