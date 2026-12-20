import 'package:material_ui/material_ui.dart';

import '../game_info.dart';
import '../turns/turn_game.dart';
import '../turns/turn_game_screen.dart';
import '../turns/word_banks.dart';
import 'drawing_canvas.dart';

class DrawingScreen extends StatefulWidget {
  const DrawingScreen({super.key, this.turnSeconds = 90, this.game});

  /// Time of a turn, chosen on the setup screen.
  final int turnSeconds;

  /// Injected by tests.
  final TurnGame? game;

  @override
  State<DrawingScreen> createState() => _DrawingScreenState();
}

class _DrawingScreenState extends State<DrawingScreen> {
  /// The last drawing, shown beside the word at the end of the turn.
  final _sketch = Sketch();

  @override
  Widget build(BuildContext context) {
    return TurnGameScreen(
      info: drawingInfo,
      bank: drawingWords,
      turnSeconds: widget.turnSeconds,
      clockBeside: true,
      game: widget.game,
      // A new sheet for each word.
      playArea: (context, game, s) =>
          DrawingCanvas(key: ValueKey(game.word), sketch: _sketch, scale: s),
      resultArt: (context, game, s) =>
          _sketch.isEmpty ? null : SketchView(sketch: _sketch, scale: s),
    );
  }
}
