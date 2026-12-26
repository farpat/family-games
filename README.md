# Jeux en famille

Party games for the family, on one shared phone or tablet, with a TV as a second screen if you want.

## Start

- `cp .env.example .env`, then write your [Groq key](https://console.groq.com/keys) in it. Groq writes new words; without a key or a network, the games use the words of the app. The key ends up inside the APK: keep that file private.
- `make adb-install`: build the app and install it on the device plugged in by USB.
- `make flutter-run`: the same with hot reload.
- `make adb-screenshot`: take a small picture of the screen of that device.
- `make flutter-test` and `make flutter-analyze`: check the code.
- `make sounds`: write the sounds again after a change in `tool/make_sounds.dart`.

## How the project is organised

```text
lib/
  main.dart            starts the app, or the TV board on a second screen
  menu_screen.dart     the table with one card per game
  theme.dart           colours, text style, screen scale
  sounds.dart          the list of the sounds
  secret_screen.dart   covers the TV before a secret word is drawn
  player_names.dart    the names of the last players
  saved_file.dart      where the files kept between two evenings go
  voice.dart           reads a text aloud
  games/
    game_info.dart     name, colour and picture of each game
    two_letters/       buzzer game
    hangman/           letter by letter game
    goose/             race on a board, with actions and truths
    turns/             rules and screen shared by the four games below
    mimes/ drawing/ forbidden/
    forehead/          phone on the forehead, yes or no questions
    impostor/          one player has another word
    riddle/            three clues read aloud, find the answer
  words/               new words from Groq, kept on the phone in advance, and the cards already played
  tv/                  the board shown on the TV
  widgets/             cards, tiles, buttons, clock, setup screen, secret deal
android/…/MainActivity.kt   second screen and protection of the secret word
android/…/Voice.kt          the French voice of the phone
tool/make_sounds.dart       makes every file of assets/sounds
test/                       rules, words, and a full turn of each game
```

Each game keeps its rules (`*_game.dart`, no display) apart from its screen (`*_screen.dart`). The built-in words are in `games/turns/word_banks.dart`, `games/forbidden/forbidden_words.dart`, `games/forehead/forehead_words.dart` and `games/goose/goose_cards.dart`.

To add a game: its `GameInfo` in `game_info.dart`, its folder in `games/`, its card in `menu_screen.dart`. If its words come from Groq, add a `WordKind` in `words/word_kind.dart`.
