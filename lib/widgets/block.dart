import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A thick block, like a letter tile on a table. [pressed] goes from 0 to 1
/// and sinks the top into the edge, without moving what is around.
class Block extends StatelessWidget {
  const Block({
    super.key,
    required this.scale,
    required this.thickness,
    required this.radius,
    required this.child,
    this.pressed = 0,
    this.color = AppColors.text,
    this.edgeColor = AppColors.tileEdge,
    this.borderColor,
  });

  final double scale;
  final double thickness;
  final double radius;
  final double pressed;
  final Color color;
  final Color edgeColor;
  final Color? borderColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final depth = thickness * scale;
    final sunk = depth * 0.8 * pressed;
    return Padding(
      padding: EdgeInsets.only(bottom: depth),
      child: Transform.translate(
        offset: Offset(0, sunk),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(radius * scale),
            border: switch (borderColor) {
              null => null,
              final color => Border.all(
                color: color,
                width: max(2 * scale, 1.5),
              ),
            },
            boxShadow: [
              BoxShadow(color: edgeColor, offset: Offset(0, depth - sunk)),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A button that sinks under the finger. Paper or the color of the game for
/// the main action, wood for the others.
class BlockButton extends StatefulWidget {
  const BlockButton({
    super.key,
    required this.label,
    this.color = AppColors.wood,
    required this.scale,
    required this.onPressed,
    this.icon,
    this.fontSize = 26,
    this.verticalPadding = 16,
  });

  final String label;

  final Color color;
  final double scale;
  final VoidCallback onPressed;
  final IconData? icon;
  final double fontSize;
  final double verticalPadding;

  @override
  State<BlockButton> createState() => _BlockButtonState();
}

class _BlockButtonState extends State<BlockButton> {
  bool _pressed = false;

  void _setPressed(bool pressed) => setState(() => _pressed = pressed);

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    final size = widget.fontSize * s;
    final wood = widget.color == AppColors.wood;
    // Light text on a dark button (wood, red), dark text on a light one.
    final foreground = widget.color.computeLuminance() < 0.2
        ? AppColors.text
        : AppColors.ink;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) {
          _setPressed(true);
          HapticFeedback.selectionClick();
        },
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onPressed,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: _pressed ? 1 : 0),
          duration: const Duration(milliseconds: 70),
          builder: (context, pressed, child) => Block(
            scale: s,
            thickness: 8,
            radius: 22,
            pressed: pressed,
            color: widget.color,
            edgeColor: Color.lerp(widget.color, Colors.black, 0.35)!,
            borderColor: wood ? AppColors.woodEdge : null,
            child: child!,
          ),
          child: Container(
            // 44 px is the smallest comfortable touch target.
            constraints: const BoxConstraints(minHeight: 44),
            padding: EdgeInsets.symmetric(
              horizontal: 32 * s,
              vertical: widget.verticalPadding * s,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon case final icon?) ...[
                  Icon(icon, size: size * 1.2, color: foreground),
                  SizedBox(width: 10 * s),
                ],
                // Shrinks instead of overflowing in a narrow column.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      widget.label,
                      style: appText(
                        size,
                        weight: 800,
                        color: foreground,
                        height: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
