import 'package:flutter/services.dart';

/// Reads a text aloud with the French voice of the phone. Android only for
/// now: elsewhere a passenger reads the screen.
abstract final class Voice {
  static const _channel = MethodChannel('family_games/voice');

  /// Done once the text is said or stopped. False when the phone has no voice.
  static Future<bool> say(String text) async {
    try {
      return await _channel.invokeMethod<bool>('say', text) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } on PlatformException {
      // Nothing to stop.
    } on MissingPluginException {
      // Tests and platforms without the channel.
    }
  }
}
