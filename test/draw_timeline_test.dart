import 'package:family_games/games/two_letters/draw_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (name, reel) in [
    ('theme', themeReel),
    ('first letter', firstLetterReel),
    ('second letter', secondLetterReel),
  ]) {
    test('the $name reel clicks between two cells and ends on the last', () {
      for (final (cell, ms) in reel.clicksMs.indexed) {
        expect(reel.positionAt(ms), closeTo(cell + 0.5, 0.001));
      }
      expect(reel.clicksMs.last, lessThan(reel.stopMs));
      expect(reel.positionAt(drawMs.toDouble()), reel.steps);
    });
  }
}
