import 'package:family_games/games/drawing/drawing_canvas.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a palm on the sheet does not bend the line', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: DrawingCanvas(sketch: Sketch(), scale: 1)),
      ),
    );
    final finger = await tester.startGesture(const Offset(50, 50), pointer: 1);
    final palm = await tester.startGesture(const Offset(400, 300), pointer: 2);
    await finger.moveTo(const Offset(80, 80));
    await tester.pump();

    // The line of the finger, then a dot for the palm.
    expect(
      find.descendant(
        of: find.byType(ClipRRect),
        matching: find.byType(CustomPaint),
      ),
      paints
        ..rect()
        ..path()
        ..circle(x: 400, y: 300),
    );
    await finger.up();
    await palm.up();
  });

  testWidgets('the drawing stays once the sheet is gone', (tester) async {
    final sketch = Sketch();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: DrawingCanvas(sketch: sketch, scale: 1)),
      ),
    );
    expect(sketch.isEmpty, isTrue);
    await tester.tapAt(const Offset(60, 60));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              height: 100,
              child: SketchView(sketch: sketch, scale: 1),
            ),
          ),
        ),
      ),
    );
    expect(sketch.isEmpty, isFalse);
    expect(
      find.byType(SketchView),
      paints
        ..rect()
        ..circle(),
    );
  });
}
