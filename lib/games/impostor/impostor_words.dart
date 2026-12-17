import '../../words/secret_word.dart';

/// Two close words: the group gets one, the impostor the other.
const Map<String, List<(String, String)>> impostorPairs = {
  'Lieu': [
    ('Plage', 'Piscine'),
    ('Cinéma', 'Théâtre'),
    ('Boulangerie', 'Pâtisserie'),
    ('Forêt', 'Parc'),
    ('Hôtel', 'Camping'),
    ('Zoo', 'Ferme'),
    ('Gare', 'Aéroport'),
    ('Bibliothèque', 'Librairie'),
  ],
  'Nourriture': [
    ('Pizza', 'Quiche'),
    ('Crêpe', 'Gaufre'),
    ('Frites', 'Chips'),
    ('Miel', 'Confiture'),
    ('Glace', 'Yaourt'),
    ('Orange', 'Citron'),
    ('Croissant', 'Brioche'),
    ('Pâtes', 'Riz'),
  ],
  'Animal': [
    ('Chien', 'Loup'),
    ('Cheval', 'Âne'),
    ('Abeille', 'Guêpe'),
    ('Requin', 'Dauphin'),
    ('Lapin', 'Écureuil'),
    ('Grenouille', 'Crocodile'),
    ('Canard', 'Cygne'),
    ('Lion', 'Tigre'),
  ],
  'Objet': [
    ('Parapluie', 'Parasol'),
    ('Montre', 'Réveil'),
    ('Canapé', 'Lit'),
    ('Fourchette', 'Cuillère'),
    ('Stylo', 'Crayon'),
    ('Valise', 'Cartable'),
    ('Lampe', 'Bougie'),
    ('Serviette', 'Couverture'),
  ],
  'Métier': [
    ('Pompier', 'Policier'),
    ('Médecin', 'Vétérinaire'),
    ('Coiffeur', 'Maquilleur'),
    ('Cuisinier', 'Serveur'),
    ('Chanteur', 'Acteur'),
    ('Maçon', 'Plombier'),
    ('Magicien', 'Clown'),
    ('Pilote', 'Astronaute'),
  ],
  'Loisir': [
    ('Football', 'Rugby'),
    ('Ski', 'Patinage'),
    ('Danse', 'Gymnastique'),
    ('Vélo', 'Trottinette'),
    ('Peinture', 'Dessin'),
    ('Pêche', 'Plongée'),
    ('Guitare', 'Violon'),
    ('Karaoké', 'Concert'),
  ],
};

/// The same pairs, as the AI writes them.
final List<SecretWord> impostorBank = [
  for (final MapEntry(key: theme, value: pairs) in impostorPairs.entries)
    for (final (word, close) in pairs) SecretWord(theme, word, [close]),
];
