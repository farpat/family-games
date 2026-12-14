import 'dart:io';

import 'package:audioplayers/audioplayers.dart';

/// Short sounds of the games, made with ffmpeg (see assets/sounds).
enum Sound {
  /// A team found the word.
  found('found.wav'),

  /// The time is over, or the player gave up.
  gong('gong.wav'),

  /// The clock starts.
  start('start.wav'),

  /// One of the last seconds.
  tick('tick.wav'),

  /// A team pressed its buzzer.
  buzz('buzz.wav'),

  /// The draw of a round: a roll, then a crash when the last letter lands.
  drumroll('drumroll.wav');

  const Sound(this.file);

  final String file;

  static final _players = <Sound, AudioPlayer>{};

  /// Off in tests, where no audio plugin runs.
  static final bool _enabled = !Platform.environment.containsKey(
    'FLUTTER_TEST',
  );

  /// Plays the sound from the start, without waiting for it.
  void play() {
    if (!_enabled) return;
    final player = _players.putIfAbsent(this, () {
      final player = AudioPlayer();
      player.setPlayerMode(PlayerMode.lowLatency);
      player.setReleaseMode(ReleaseMode.stop);
      return player;
    });
    // A sound that fails must never stop the game.
    player
        .stop()
        .then((_) => player.play(AssetSource('sounds/$file')))
        .catchError((_) {});
  }
}
