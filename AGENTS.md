# Jeux en famille

Application Flutter de jeux de soirée en famille, sur un téléphone ou une tablette, avec une télé en second écran.
Commandes, rangement du code et ajout d'un jeu : `README.md`, à lire avant de toucher à `lib/`.

## Contrôles avant un commit

`make dart-format`, `make flutter-analyze`, puis `make flutter-test`
(un seul fichier : `make flutter-test ARGS="test/hangman_game_test.dart"`).

## Règles

- Les règles d'un jeu vivent dans `*_game.dart`, sans affichage ; l'écran, dans `*_screen.dart`.
- Un jeu reste jouable sans réseau ni clé Groq : il a ses propres mots dans l'application.
- Les fichiers de `assets/sounds/` sont générés : modifier `tool/make_sounds.dart`, puis `make sounds`.
