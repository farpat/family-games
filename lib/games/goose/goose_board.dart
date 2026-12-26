import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../widgets/goose_picture.dart';
import '../game_info.dart';
import '../team.dart';
import 'goose_game.dart';

/// The grid of each board size: columns and rows, all filled by the path.
const gooseGrids = {28: (7, 4), 40: (8, 5), 54: (9, 6)};

/// The path of a goose game: it turns around the board, from the bottom left
/// corner to the middle. Gives the column and the row of each square.
List<(int, int)> spiral(int columns, int rows) {
  var (left, top, right, bottom) = (0, 0, columns - 1, rows - 1);
  final path = <(int, int)>[];
  while (left <= right && top <= bottom) {
    for (var x = left; x <= right; x++) {
      path.add((x, bottom));
    }
    for (var y = bottom - 1; y >= top; y--) {
      path.add((right, y));
    }
    if (top < bottom) {
      for (var x = right - 1; x >= left; x--) {
        path.add((x, top));
      }
    }
    if (left < right) {
      for (var y = top + 1; y < bottom; y++) {
        path.add((left, y));
      }
    }
    left++;
    top++;
    right--;
    bottom--;
  }
  return path;
}

class GooseBoard extends StatelessWidget {
  const GooseBoard({super.key, required this.game, required this.scale});

  final GooseGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final (columns, rows) = gooseGrids[game.squares]!;
    final path = spiral(columns, rows);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / columns;
        final height = box.maxHeight / rows;
        final gap = 14 * scale;
        Offset centerOf(int index) {
          final (x, y) = path[index];
          return Offset((x + 0.5) * width, (y + 0.5) * height);
        }

        final pawn = min(width, height) * 0.5;
        final together =
            game.positionOf(Team.blue) == game.positionOf(Team.red);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _Path([
                  for (var i = 0; i < path.length; i++) centerOf(i),
                ], gap * 1.4),
              ),
            ),
            for (var i = 0; i < path.length; i++)
              Positioned.fromRect(
                rect: Rect.fromCenter(
                  center: centerOf(i),
                  width: width - gap,
                  height: height - gap,
                ),
                child: _SquareTile(
                  square: game.squareAt(i),
                  number: i,
                  level: game.levelAt(i),
                  scale: scale,
                ),
              ),
            // The team that plays is on top.
            for (final team in [game.team.other, game.team])
              AnimatedPositioned(
                key: ValueKey(team),
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOut,
                left:
                    centerOf(game.positionOf(team)).dx -
                    pawn / 2 +
                    (together ? (team == Team.blue ? -1 : 1) * pawn * 0.4 : 0),
                top: centerOf(game.positionOf(team)).dy - pawn * 0.4,
                child: _Pawn(team: team, size: pawn),
              ),
          ],
        );
      },
    );
  }
}

/// The road under the squares: it shows the way.
class _Path extends CustomPainter {
  const _Path(this.points, this.width);

  final List<Offset> points;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()..addPolygon(points, false),
      Paint()
        ..color = AppColors.woodEdge
        ..strokeWidth = width
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(_Path old) => old.points.first != points.first;
}

class _SquareTile extends StatelessWidget {
  const _SquareTile({
    required this.square,
    required this.number,
    required this.level,
    required this.scale,
  });

  final Square square;
  final int number;
  final int level;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final color = switch (square) {
      // Stronger near the end, where the cards are harder.
      Square.card => switch (level) {
        1 => gooseInfo.color,
        2 => const Color(0xFFEE93A8),
        _ => const Color(0xFFE8708A),
      },
      Square.goose => const Color(0xFFB8D8C2),
      Square.well => const Color(0xFFB9D3EA),
      Square.finish => const Color(0xFFF0D59A),
      Square.start || Square.plain => AppColors.paper,
    };
    final icon = switch (square) {
      Square.card => Icons.style_rounded,
      Square.well => Icons.water_rounded,
      Square.finish => Icons.flag_rounded,
      Square.start => Icons.home_rounded,
      Square.goose || Square.plain => null,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14 * s),
        boxShadow: [
          BoxShadow(
            color: Color.lerp(color, Colors.black, 0.35)!,
            offset: Offset(0, 5 * s),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 8 * s,
            top: 2 * s,
            child: Text(
              '$number',
              semanticsLabel: switch (square) {
                Square.card => 'Case $number, carte de niveau $level',
                Square.goose => 'Case $number, oie',
                Square.well => 'Case $number, puits',
                Square.finish => 'Case $number, arrivée',
                Square.start => 'Départ',
                Square.plain => 'Case $number',
              },
              style: appText(20 * s, weight: 800, color: AppColors.ink),
            ),
          ),
          if (icon != null)
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 40 * s, color: AppColors.ink),
                  // The flames of the card: the level is not told by the color
                  // alone.
                  if (square == Square.card)
                    for (var i = 1; i < level; i++)
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 24 * s,
                        color: AppColors.ink,
                      ),
                ],
              ),
            ),
          if (square == Square.goose)
            const Center(
              child: FractionallySizedBox(
                widthFactor: 0.8,
                heightFactor: 0.9,
                child: CustomPaint(painter: GoosePicture()),
              ),
            ),
        ],
      ),
    );
  }
}

class _Pawn extends StatelessWidget {
  const _Pawn({required this.team, required this.size});

  final Team team;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: "Pion de l'${team.name.toLowerCase()}",
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: team.band,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.paper, width: size * 0.07),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              offset: Offset(0, size * 0.09),
              blurRadius: size * 0.1,
            ),
          ],
        ),
        // Not by the color alone.
        child: Text(
          team.shortName[0],
          style: appText(size * 0.5, weight: 800, height: 1),
        ),
      ),
    );
  }
}
