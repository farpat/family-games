import 'package:flutter/widgets.dart';

import 'secure_screen.dart';
import 'tv/tv_link.dart';

/// Keeps a secret word off the TV. The order matters, because the TV shows
/// the phone with no delay: the TV is covered BEFORE the word is drawn, and
/// the word is gone BEFORE the TV shows the phone again.
abstract final class SecretScreen {
  static int _lastCall = 0;

  /// Draw the word only once this is done.
  static Future<void> cover(TvState board) async {
    _lastCall++;
    await SecureScreen.enable();
    await TvLink.show(board);
  }

  /// Call it in the same frame as the change that removes the word.
  static Future<void> uncover() async {
    final call = ++_lastCall;
    await WidgetsBinding.instance.endOfFrame;
    // A new word is on its way: the TV stays covered.
    if (call != _lastCall) return;
    await SecureScreen.disable();
    await TvLink.hide();
  }
}
