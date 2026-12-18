import 'package:flutter/services.dart';

/// Hears one answer in French with the phone. Android only: elsewhere the
/// players judge the answer themselves.
abstract final class Ears {
  static const _channel = MethodChannel('family_games/ears');

  /// Asks for the microphone once, before the game.
  static Future<void> prepare() async {
    try {
      await _channel.invokeMethod<bool>('prepare');
    } on PlatformException {
      // The game goes on without ears.
    } on MissingPluginException {
      // Tests and platforms without the channel.
    }
  }

  /// What the phone heard, best guess first. Null when it heard nothing or
  /// cannot listen.
  static Future<List<String>?> listen() async {
    try {
      return (await _channel.invokeListMethod<String>('listen'));
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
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
