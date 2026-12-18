import 'package:flutter/services.dart';

enum TiltDirection { down, up }

/// The phone turns its screen to the floor or to the ceiling. Android only:
/// elsewhere the stream stays empty and the buttons do the job.
abstract final class Tilt {
  static const _channel = EventChannel('family_games/tilt');

  static Stream<TiltDirection> get events => _channel
      .receiveBroadcastStream()
      .map((event) => event == 'down' ? TiltDirection.down : TiltDirection.up)
      .handleError((Object _) {});
}
