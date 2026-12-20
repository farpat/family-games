import '../../words/secret_word.dart';

/// Answers and their three clues, the hardest first, by theme: general
/// knowledge.
///
/// Written by hand: the AI gave false or clumsy clues. Each fact was checked.
const Map<String, Map<String, List<String>>> riddles = {
  'Personnage historique': {
    'Napoléon': [
      'J\'ai fini ma vie sur l\'île de Sainte-Hélène',
      'Je suis né en Corse',
      'J\'ai été empereur des Français',
    ],
    'Jeanne d\'Arc': [
      'J\'entendais des voix',
      'J\'ai été brûlée à Rouen',
      'Jeune paysanne, j\'ai mené l\'armée contre les Anglais',
    ],
    'Christophe Colomb': [
      'Je cherchais une route vers les Indes',
      'Je suis parti d\'Espagne avec trois navires',
      'En 1492, j\'ai découvert l\'Amérique',
    ],
    'Neil Armstrong': [
      'J\'étais pilote d\'essai avant de devenir astronaute',
      'Je suis parti avec la mission Apollo 11',
      'J\'ai été le premier homme à marcher sur la Lune',
    ],
  },
  'Savant ou inventeur': {
    'Marie Curie': [
      'Je suis née en Pologne et j\'ai travaillé à Paris',
      'J\'ai reçu deux prix Nobel',
      'J\'ai découvert le radium',
    ],
    'Einstein': [
      'Mon cerveau a été gardé après ma mort',
      'J\'ai reçu le prix Nobel de physique en 1921',
      'Je suis le savant de E = mc²',
    ],
  },
  'Artiste ou écrivain': {
    'Mozart': [
      'Je composais déjà de la musique à cinq ans',
      'Je suis né à Salzbourg',
      'J\'ai écrit La Flûte enchantée',
    ],
    'Léonard de Vinci': [
      'J\'écrivais à l\'envers, comme dans un miroir',
      'J\'ai dessiné des machines volantes',
      'J\'ai peint la Joconde',
    ],
    'Victor Hugo': [
      'J\'ai vécu en exil sur l\'île de Guernesey',
      'J\'ai écrit Notre-Dame de Paris',
      'J\'ai écrit Les Misérables',
    ],
    'Jules Verne': [
      'J\'ai imaginé un voyage vers la Lune bien avant les fusées',
      'Je suis né à Nantes',
      'J\'ai écrit Le Tour du monde en quatre-vingts jours',
    ],
    'Charlie Chaplin': [
      'Je n\'ai presque jamais parlé dans mes films',
      'Je porte un chapeau melon et une canne',
      'On m\'appelle Charlot',
    ],
  },
  'Héros de livre': {
    'Astérix': [
      'Mon village résiste encore et toujours à l\'envahisseur',
      'Mon meilleur ami livre des menhirs',
      'Je bois de la potion magique pour battre les Romains',
    ],
    'Le Petit Prince': [
      'Je viens de l\'astéroïde B 612',
      'J\'ai apprivoisé un renard',
      'Je demande : « Dessine-moi un mouton »',
    ],
  },
  'Pays': {
    'Le Japon': [
      'On y fête la floraison des cerisiers',
      'Je suis un pays de milliers d\'îles',
      'Mon drapeau est un rond rouge sur fond blanc',
    ],
    'L\'Égypte': [
      'Le Nil me traverse du sud au nord',
      'Le Sphinx garde mon désert',
      'Je suis le pays des pyramides et des pharaons',
    ],
    'L\'Italie': [
      'Saint-Marin et le Vatican sont au milieu de moi',
      'La pizza est née chez moi',
      'J\'ai la forme d\'une botte',
    ],
    'L\'Australie': [
      'Je suis à la fois un pays et un continent',
      'La Grande Barrière de corail longe mes côtes',
      'Je suis le pays des kangourous',
    ],
    'Le Brésil': [
      'On y parle portugais',
      'La plus grande partie de l\'Amazonie est chez moi',
      'Mon équipe de football a gagné cinq Coupes du monde',
    ],
    'Le Canada': [
      'J\'ai deux langues officielles',
      'Ma capitale est Ottawa',
      'Une feuille d\'érable est sur mon drapeau',
    ],
  },
  'Monument': {
    'La tour Eiffel': [
      'Je devais être démontée au bout de vingt ans',
      'Je suis plus grande en été qu\'en hiver',
      'On m\'appelle la Dame de fer de Paris',
    ],
    'La statue de la Liberté': [
      'Gustave Eiffel a construit mon squelette',
      'La France m\'a offerte aux États-Unis',
      'Je lève une torche à l\'entrée de New York',
    ],
    'La Grande Muraille': [
      'On a mis des siècles à me construire',
      'Je protégeais un empire des peuples du nord',
      'Je serpente sur des milliers de kilomètres en Chine',
    ],
    'Le Mont-Saint-Michel': [
      'Je suis en Normandie, tout près de la Bretagne',
      'La mer m\'entoure à marée haute',
      'Une abbaye se dresse à mon sommet',
    ],
    'Le Louvre': [
      'J\'ai d\'abord été un château fort, puis un palais royal',
      'Une pyramide de verre se dresse devant moi',
      'Musée de Paris, je garde la Joconde',
    ],
    'Le château de Versailles': [
      'Un traité de paix y a été signé en 1919',
      'Ma galerie des Glaces compte 357 miroirs',
      'Louis XIV y a installé sa cour',
    ],
  },
  'Invention ou objet célèbre': {
    'La Joconde': [
      'On m\'a volée en 1911',
      'Je suis protégée par une vitre blindée',
      'Léonard de Vinci m\'a peinte avec un sourire mystérieux',
    ],
    'Le Titanic': [
      'On disait que je ne pouvais pas couler',
      'Mon premier voyage, en 1912, a été le dernier',
      'J\'ai coulé après avoir heurté un iceberg',
    ],
    'Le piano': [
      'J\'ai quatre-vingt-huit touches',
      'Chopin a écrit presque toute sa musique pour moi',
      'Mes touches sont blanches et noires',
    ],
  },
  'Histoire': {
    'La Révolution française': [
      'La Déclaration des droits de l\'homme est née pendant moi',
      'J\'ai commencé en 1789',
      'La prise de la Bastille ouvre mon histoire',
    ],
  },
  'Sport': {
    'Le Tour de France': [
      'Je suis né en 1903',
      'Mon leader porte un maillot jaune',
      'Course cycliste, je finis sur les Champs-Élysées',
    ],
    'Les Jeux olympiques': [
      'Je suis né en Grèce antique',
      'Je reviens tous les quatre ans',
      'Mon symbole est fait de cinq anneaux',
    ],
  },
  'Espace': {
    'Mars': [
      'J\'ai deux petites lunes, Phobos et Déimos',
      'Des robots roulent sur mon sol',
      'On m\'appelle la planète rouge',
    ],
    'Saturne': [
      'Je suis si légère que je pourrais flotter sur l\'eau',
      'Je suis la deuxième plus grosse planète',
      'Mes anneaux sont les plus beaux du système solaire',
    ],
    'Le Soleil': [
      'Ma lumière met huit minutes à vous parvenir',
      'Je suis une étoile',
      'Je me lève à l\'est et me couche à l\'ouest',
    ],
  },
  'Corps humain': {
    'Le cœur': [
      'Je bats environ cent mille fois par jour',
      'J\'ai quatre cavités',
      'Je pompe le sang dans tout le corps',
    ],
  },
  'Animal': {
    'Les dinosaures': [
      'Les oiseaux sont nos descendants',
      'Une météorite a mis fin à notre règne',
      'Le T. rex est le plus célèbre d\'entre nous',
    ],
    'La baleine': [
      'Mon chant porte à des centaines de kilomètres',
      'Je suis le plus gros animal qui ait jamais existé',
      'Je souffle un jet d\'eau en remontant respirer',
    ],
    'Le guépard': [
      'Je ne sais pas rugir',
      'Mes taches sont pleines, pas en anneaux',
      'Je suis l\'animal le plus rapide sur terre',
    ],
    'Le dauphin': [
      'Je dors avec une moitié du cerveau à la fois',
      'Je me repère grâce à l\'écho',
      'Mammifère marin, j\'adore sauter hors de l\'eau',
    ],
    'Le koala': [
      'Je dors jusqu\'à vingt heures par jour',
      'Je ne mange que des feuilles d\'eucalyptus',
      'Je vis dans les arbres d\'Australie',
    ],
  },
  'Nature et géographie': {
    'Le Sahara': [
      'Il y a eu des lacs et des girafes chez moi',
      'Je suis le plus grand désert chaud du monde',
      'Mes dunes couvrent le nord de l\'Afrique',
    ],
    'L\'Everest': [
      'Les Népalais m\'appellent Sagarmatha',
      'Hillary et Tenzing m\'ont gravi les premiers, en 1953',
      'Je suis la plus haute montagne du monde',
    ],
    'L\'Amazone': [
      'Je traverse la plus grande forêt tropicale du monde',
      'Je finis ma course au Brésil',
      'Je suis le fleuve le plus puissant du monde',
    ],
  },
  'Cuisine': {
    'Le chocolat': [
      'Les Aztèques me buvaient avec du piment',
      'Je viens de la fève de cacao',
      'On me croque à Pâques en forme d\'œuf',
    ],
    'La pizza': [
      'Une reine d\'Italie m\'a donné son nom',
      'Je suis née à Naples',
      'Je suis une pâte garnie de tomate et de fromage',
    ],
  },
};

/// Each riddle of the bank: its theme, its answer and its clues.
final List<SecretWord> riddleBank = [
  for (final MapEntry(key: theme, value: answers) in riddles.entries)
    for (final MapEntry(key: answer, value: clues) in answers.entries)
      SecretWord(theme, answer, clues),
];
