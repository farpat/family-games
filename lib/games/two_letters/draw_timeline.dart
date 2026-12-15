import 'dart:math';

/// One reel of the draw. It starts fast, slows down, then locks on its
/// last cell. Plain Dart: the sound generator uses the same times, so each
/// click is heard when a cell goes by.
class Reel {
  const Reel({required this.stopMs, required this.steps});

  /// When the reel locks.
  final double stopMs;

  /// Number of cells that go by before the last one.
  final int steps;

  /// Speed at the stop, compared to the average speed. Above zero, so the
  /// reel hits its stop instead of creeping to it.
  static const _endSpeed = 0.28;
  static const _a = 2 - _endSpeed;
  static const _b = 1 - _endSpeed;

  /// Time for the small rebound after the stop.
  static const settleMs = 300.0;

  bool isLocked(double ms) => ms >= stopMs;

  /// Position in cells: 0 at the start, [steps] once locked.
  double positionAt(double ms) {
    if (ms <= 0) return 0;
    if (ms < stopMs) {
      final x = ms / stopMs;
      return steps * (_a * x - _b * x * x);
    }
    final after = ms - stopMs;
    if (after >= settleMs) return steps.toDouble();
    const pulse = 2 * pi / 200;
    final speed = steps * _endSpeed / stopMs;
    return steps + speed / pulse * exp(-after / 70) * sin(after * pulse);
  }

  /// 1 when the reel locks, then down to 0 during the rebound.
  double impactAt(double ms) {
    if (ms < stopMs) return 0;
    return max(0, 1 - (ms - stopMs) / settleMs);
  }

  /// The moments when the window shows half of two cells.
  List<double> get clicksMs => [
    for (var cell = 0; cell < steps; cell++)
      stopMs * (_a - sqrt(_a * _a - 4 * _b * (cell + 0.5) / steps)) / (2 * _b),
  ];
}

/// The theme locks first, then each letter. The last one takes its time.
const themeReel = Reel(stopMs: 750, steps: 7);
const firstLetterReel = Reel(stopMs: 1450, steps: 15);
const secondLetterReel = Reel(stopMs: 2300, steps: 21);

const drawMs = 2600;
