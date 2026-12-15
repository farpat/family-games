/// What the player says with the phone on the forehead.
enum TiltMove {
  /// The screen goes down, towards the floor.
  found,

  /// The screen goes up, towards the ceiling.
  passed,
}

/// Reads the moves of the phone from the gravity across its screen: 0 when
/// the phone stands up, -9.8 when the screen looks at the floor, 9.8 when it
/// looks at the ceiling.
class TiltReader {
  static const _upright = 3.5;
  static const _tilted = 6.5;

  /// Part of a new value that counts: a laugh or a jump is not a move.
  static const _weight = 0.2;

  double? _gravity;
  bool _armed = false;

  /// True while the phone stands up.
  bool get upright => switch (_gravity) {
    final gravity? => gravity.abs() < _upright,
    null => false,
  };

  /// The move that has just been made. The phone must stand up again before
  /// the next one: one tilt is one word.
  TiltMove? read(double value) {
    final before = _gravity ?? value;
    final gravity = _gravity = before + (value - before) * _weight;
    if (upright) _armed = true;
    if (!_armed || gravity.abs() < _tilted) return null;
    _armed = false;
    return gravity < 0 ? TiltMove.found : TiltMove.passed;
  }
}
