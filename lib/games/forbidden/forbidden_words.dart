import '../turns/word_banks.dart';
import 'bank/animal_cards.dart';
import 'bank/food_cards.dart';
import 'bank/hobby_cards.dart';
import 'bank/job_cards.dart';
import 'bank/object_cards.dart';
import 'bank/place_cards.dart';

/// Words to explain, by theme, each with the 5 words the player must not
/// say, the most obvious first: with fewer, the game keeps the first ones.
/// No AI: in a game, no card comes back before all the others.
final Map<String, Map<String, List<String>>> forbiddenBank = {
  'Objet': {...objectCards, ..._firstCards['Objet']!},
  'Animal': {...animalCards, ..._firstCards['Animal']!},
  'Nourriture': {...foodCards, ..._firstCards['Nourriture']!},
  'Lieu': {...placeCards, ..._firstCards['Lieu']!},
  'Métier': {...jobCards, ..._firstCards['Métier']!},
  'Loisir': {...hobbyCards, ..._firstCards['Loisir']!},
};

/// The first cards of the game, kept with the others.
const Map<String, Map<String, List<String>>> _firstCards = {
  'Objet': {
    'Parapluie': ['Pluie', 'Ouvrir', 'Mouillé', 'Temps', 'Protéger'],
    'Réveil': ['Matin', 'Sonner', 'Heure', 'Dormir', 'Lever'],
    'Brosse à dents': ['Dents', 'Dentifrice', 'Bouche', 'Laver', 'Soir'],
    'Ciseaux': ['Couper', 'Papier', 'Lames', 'Coiffeur', 'Pointu'],
    'Bougie': ['Flamme', 'Cire', 'Allumer', 'Anniversaire', 'Souffler'],
    'Oreiller': ['Lit', 'Tête', 'Dormir', 'Plume', 'Taie'],
    'Télécommande': ['Télé', 'Bouton', 'Chaîne', 'Piles', 'Canapé'],
    'Valise': ['Voyage', 'Vêtements', 'Roulettes', 'Avion', 'Bagage'],
    'Lunettes': ['Yeux', 'Voir', 'Verres', 'Soleil', 'Nez'],
    'Clé': ['Porte', 'Serrure', 'Ouvrir', 'Maison', 'Trousseau'],
  },
  'Animal': {
    'Girafe': ['Cou', 'Long', 'Afrique', 'Taches', 'Grand'],
    'Pingouin': ['Glace', 'Noir', 'Blanc', 'Oiseau', 'Froid'],
    'Abeille': ['Miel', 'Piquer', 'Fleur', 'Ruche', 'Jaune'],
    'Escargot': ['Coquille', 'Lent', 'Bave', 'Salade', 'Cornes'],
    'Kangourou': ['Sauter', 'Poche', 'Australie', 'Bébé', 'Queue'],
    'Chouette': ['Nuit', 'Oiseau', 'Hibou', 'Yeux', 'Arbre'],
    'Requin': ['Mer', 'Dents', 'Poisson', 'Aileron', 'Dangereux'],
    'Zèbre': ['Rayures', 'Cheval', 'Noir', 'Blanc', 'Afrique'],
  },
  'Nourriture': {
    'Pizza': ['Italie', 'Fromage', 'Four', 'Tomate', 'Pâte'],
    'Crêpe': ['Bretagne', 'Poêle', 'Pâte', 'Sucre', 'Chandeleur'],
    'Croissant': ['Matin', 'Beurre', 'Boulangerie', 'Petit-déjeuner', 'Lune'],
    'Frites': ['Pomme de terre', 'Huile', 'Ketchup', 'Belgique', 'Cornet'],
    'Raclette': ['Fromage', 'Fondu', 'Hiver', 'Appareil', 'Charcuterie'],
    'Popcorn': ['Maïs', 'Cinéma', 'Éclater', 'Sucré', 'Salé'],
    'Sushi': ['Japon', 'Riz', 'Poisson', 'Baguettes', 'Algue'],
    'Chocolat': ['Cacao', 'Noir', 'Lait', 'Tablette', 'Pâques'],
  },
  'Lieu': {
    'Plage': ['Sable', 'Mer', 'Soleil', 'Vacances', 'Serviette'],
    'Hôpital': ['Malade', 'Médecin', 'Soigner', 'Infirmière', 'Urgences'],
    'Bibliothèque': ['Livre', 'Lire', 'Silence', 'Emprunter', 'Étagère'],
    'Cinéma': ['Film', 'Écran', 'Salle', 'Popcorn', 'Ticket'],
    'Boulangerie': ['Pain', 'Baguette', 'Croissant', 'Boulanger', 'Gâteau'],
    'Piscine': ['Nager', 'Eau', 'Maillot', 'Plonger', 'Bassin'],
    'Aéroport': ['Avion', 'Voler', 'Valise', 'Voyage', 'Pilote'],
    'Zoo': ['Animaux', 'Cage', 'Visiter', 'Lion', 'Singe'],
  },
  'Métier': {
    'Pompier': ['Feu', 'Camion', 'Éteindre', 'Rouge', 'Sauver'],
    'Boulanger': ['Pain', 'Farine', 'Four', 'Baguette', 'Matin'],
    'Dentiste': ['Dents', 'Carie', 'Bouche', 'Docteur', 'Fauteuil'],
    'Facteur': ['Lettre', 'Courrier', 'Boîte', 'Colis', 'Timbre'],
    'Pilote': ['Avion', 'Voler', 'Ciel', 'Aéroport', 'Course'],
    'Coiffeur': ['Cheveux', 'Couper', 'Ciseaux', 'Salon', 'Brushing'],
    'Professeur': ['École', 'Élèves', 'Apprendre', 'Classe', 'Tableau'],
    'Cuisinier': ['Restaurant', 'Plat', 'Cuisine', 'Chef', 'Recette'],
  },
  'Loisir': {
    'Vélo': ['Pédaler', 'Roues', 'Guidon', 'Selle', 'Casque'],
    'Karaoké': ['Chanter', 'Micro', 'Paroles', 'Chanson', 'Écran'],
    'Camping': ['Tente', 'Nature', 'Dormir', 'Vacances', 'Caravane'],
    'Pêche': ['Poisson', 'Canne', 'Rivière', 'Hameçon', 'Ver'],
    'Ski': ['Neige', 'Montagne', 'Piste', 'Hiver', 'Bâtons'],
    'Puzzle': ['Pièces', 'Assembler', 'Image', 'Boîte', 'Coin'],
    'Jardinage': ['Plantes', 'Terre', 'Arroser', 'Fleurs', 'Potager'],
    'Bowling': ['Quilles', 'Boule', 'Strike', 'Piste', 'Chaussures'],
  },
};

/// The choices of the number of forbidden words, on the setup screen.
const forbiddenCountChoices = [3, 4, 5];

/// The same words, by theme, for the turn game.
final WordBank forbiddenWords = {
  for (final MapEntry(key: theme, value: words) in forbiddenBank.entries)
    theme: words.keys.toList(),
};

/// The first [count] forbidden words of a word to explain.
List<String> forbiddenFor(String theme, String word, {required int count}) =>
    (forbiddenBank[theme]?[word] ?? const []).take(count).toList();
