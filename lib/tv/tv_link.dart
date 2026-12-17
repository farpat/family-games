import 'package:flutter/services.dart';

/// What the TV shows while the phone keeps a secret word.
typedef TvState = ({
  String team,
  int teamColor,

  /// Empty when the team must not know it.
  String theme,
  int secondsLeft,
  int seconds,

  /// Words found this turn, or -1 when a turn has one word.
  int found,
  bool playing,

  /// Under the name while nobody plays yet.
  String waiting,
});

/// Sends a board to the TV when the phone casts as a second screen
/// (Miracast, HDMI). With plain mirroring there is no second screen, and the
/// TV shows the phone, black while the screen is secure.
/// Android only for now: elsewhere it does nothing.
abstract final class TvLink {
  static const _channel = MethodChannel('family_games/tv');

  static Future<void> show(TvState state) => _call('show', {
    'team': state.team,
    'teamColor': state.teamColor,
    'theme': state.theme,
    'secondsLeft': state.secondsLeft,
    'seconds': state.seconds,
    'found': state.found,
    'playing': state.playing,
    'waiting': state.waiting,
  });

  /// The TV mirrors the phone again.
  static Future<void> hide() => _call('hide');

  static Future<void> _call(String method, [Object? arguments]) async {
    try {
      await _channel.invokeMethod<void>(method, arguments);
    } on PlatformException {
      // No board: the TV stays black, and the game goes on.
    } on MissingPluginException {
      // Tests and platforms without the channel.
    }
  }
}
