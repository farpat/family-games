import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../theme.dart';

class _Stroke {
  _Stroke(this.color, this.width);

  final Color color;
  final double width;
  final List<Offset> points = [];
}

const _inks = [
  (color: Color(0xFF14161F), name: 'Noir'),
  (color: Color(0xFFD64545), name: 'Rouge'),
  (color: Color(0xFF3B6FD6), name: 'Bleu'),
  (color: Color(0xFF2E9E5B), name: 'Vert'),
  (color: Color(0xFFE8A93B), name: 'Jaune'),
];

/// The drawing of the last sheet. It outlives the sheet, to be shown at the
/// end of the turn.
class Sketch {
  final List<_Stroke> _strokes = [];
  Size _size = Size.zero;

  bool get isEmpty => _strokes.isEmpty || _size.isEmpty;
}

/// The [sketch] in a small frame.
class SketchView extends StatelessWidget {
  const SketchView({super.key, required this.sketch, required this.scale});

  final Sketch sketch;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: sketch._size.aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18 * scale),
        child: CustomPaint(
          painter: _StrokesPainter(sketch._strokes, drawnOn: sketch._size),
        ),
      ),
    );
  }
}

/// A white sheet to draw on, with a finger or a stylus.
class DrawingCanvas extends StatefulWidget {
  const DrawingCanvas({super.key, required this.sketch, required this.scale});

  /// Starts blank: a new sheet for each word.
  final Sketch sketch;
  final double scale;

  @override
  State<DrawingCanvas> createState() => _DrawingCanvasState();
}

class _DrawingCanvasState extends State<DrawingCanvas> {
  late final List<_Stroke> _strokes = widget.sketch._strokes..clear();

  /// The stroke of each finger on the sheet: a palm must not bend the line.
  final Map<int, _Stroke> _current = {};
  Color _ink = _inks.first.color;
  bool _eraser = false;

  void _start(int pointer, Offset point) {
    final s = widget.scale;
    final stroke = _eraser
        ? _Stroke(Colors.white, 48 * s)
        : _Stroke(_ink, 8 * s);
    _current[pointer] = stroke;
    setState(() => _strokes.add(stroke..points.add(point)));
  }

  void _extend(int pointer, Offset point) {
    setState(() => _current[pointer]?.points.add(point));
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    return Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24 * s),
            child: Listener(
              onPointerDown: (event) =>
                  _start(event.pointer, event.localPosition),
              onPointerMove: (event) =>
                  _extend(event.pointer, event.localPosition),
              onPointerUp: (event) => _current.remove(event.pointer),
              onPointerCancel: (event) => _current.remove(event.pointer),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  widget.sketch._size = constraints.biggest;
                  return CustomPaint(
                    painter: _StrokesPainter(_strokes),
                    child: const SizedBox.expand(),
                  );
                },
              ),
            ),
          ),
        ),
        SizedBox(height: 14 * s),
        Row(
          children: [
            for (final (color: ink, :name) in _inks)
              _ToolButton(
                scale: s,
                selected: !_eraser && ink == _ink,
                label: name,
                onTap: () => setState(() {
                  _ink = ink;
                  _eraser = false;
                }),
                child: Container(
                  margin: EdgeInsets.all(10 * s),
                  decoration: BoxDecoration(
                    color: ink,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.muted, width: 2),
                  ),
                ),
              ),
            _ToolButton(
              scale: s,
              selected: _eraser,
              label: 'Gomme',
              onTap: () => setState(() => _eraser = true),
              child: Icon(
                Icons.auto_fix_normal_rounded,
                size: 30 * s,
                color: AppColors.text,
              ),
            ),
            const Spacer(),
            _ToolButton(
              scale: s,
              selected: false,
              label: 'Annuler le dernier trait',
              onTap: () => setState(() {
                if (_strokes.isNotEmpty) _strokes.removeLast();
              }),
              child: Icon(
                Icons.undo_rounded,
                size: 30 * s,
                color: AppColors.text,
              ),
            ),
            _ToolButton(
              scale: s,
              selected: false,
              label: 'Tout effacer',
              onTap: () => setState(_strokes.clear),
              child: Icon(
                Icons.delete_outline_rounded,
                size: 30 * s,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.scale,
    required this.selected,
    required this.label,
    required this.onTap,
    required this.child,
  });

  final double scale;
  final bool selected;
  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = max(60 * scale, touchTarget);
    return Padding(
      padding: EdgeInsets.only(right: 8 * scale),
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Material(
          color: AppColors.wood,
          shape: CircleBorder(
            side: BorderSide(
              color: selected ? AppColors.text : AppColors.woodEdge,
              width: selected ? 4 : 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(width: size, height: size, child: child),
          ),
        ),
      ),
    );
  }
}

class _StrokesPainter extends CustomPainter {
  _StrokesPainter(this.strokes, {this.drawnOn});

  final List<_Stroke> strokes;

  /// The size of the sheet, when the drawing is shown smaller.
  final Size? drawnOn;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    if (drawnOn case final sheet?) {
      canvas.scale(size.width / sheet.width, size.height / sheet.height);
    }
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final points = stroke.points;
      if (points.length == 1) {
        canvas.drawCircle(
          points.first,
          stroke.width / 2,
          paint..style = PaintingStyle.fill,
        );
        continue;
      }
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  // The strokes list changes in place, so always repaint.
  @override
  bool shouldRepaint(_StrokesPainter oldDelegate) => true;
}
