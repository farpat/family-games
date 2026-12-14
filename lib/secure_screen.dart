import 'package:flutter/services.dart';

/// Hides the screen from mirroring (the TV gets a black screen) while a
/// secret word is shown. Android only for now: elsewhere it does nothing.
abstract final class SecureScreen {
  static const _channel = MethodChannel('family_games/secure');

  static Future<void> enable() => _call('enable');

  static Future<void> disable() => _call('disable');

  static Future<void> _call(String method) async {
    try {
      await _channel.invokeMethod<void>(method);
    } on MissingPluginException {
      // Tests and platforms without the channel.
    }
  }
}
