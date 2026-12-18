import 'dart:io';

import 'package:audioplayers/audioplayers.dart';

/// Sounds of a TV game show, with wood, tiles and cards for the small
/// moves, all made by tool/make_sounds.dart.
enum Sound {
  /// A team found the word.
  found('found.wav'),

  /// A team wins the game: a fanfare and the crowd claps.
  win('win.wav'),

  /// The time is over, or the player gave up.
  gong('gong.wav'),

  /// The clock starts.
  start('start.wav'),

  /// One of the last seconds.
  tick('tick.wav'),

  /// A team pressed its buzzer. Each team has its own pitch: the ear knows
  /// who has the hand.
  buzzBlue('buzz_blue.wav'),
  buzzRed('buzz_red.wav'),

  /// A word card turns over.
  card('card.wav'),

  /// The letter is in the word: its tile lands on the table.
  tile('tile.wav'),

  /// A pawn lands on a goose, which honks.
  goose('goose.wav'),

  /// The letter is not in the word, or the card is failed.
  wrong('wrong.wav'),

  /// The draw of a round: one click per cell of the reels, one note when
  /// each reel locks.
  draw('draw.wav');

  const Sound(this.file);

  final String file;

  static final _players = <Sound, AudioPlayer>{};

  /// Off in tests, where no audio plugin runs.
  static final bool _enabled = !Platform.environment.containsKey(
    'FLUTTER_TEST',
  );

  AudioPlayer get _player => _players.putIfAbsent(this, () {
    final player = AudioPlayer();
    player.setPlayerMode(PlayerMode.lowLatency);
    player.setReleaseMode(ReleaseMode.stop);
    return player;
  });

  /// Loads the sound, so that its first play is on time.
  void prepare() {
    if (!_enabled) return;
    _player.setSource(AssetSource('sounds/$file')).catchError((_) {});
  }

  /// Plays the sound from the start, without waiting for it.
  void play() {
    if (!_enabled) return;
    final player = _player;
    // A sound that fails must never stop the game.
    player
        .stop()
        .then((_) => player.play(AssetSource('sounds/$file')))
        .catchError((_) {});
  }
}
