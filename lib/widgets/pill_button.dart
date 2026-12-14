import 'package:material_ui/material_ui.dart';

import '../theme.dart';

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.scale,
    this.light = false,
    this.fontSize = 26,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final double scale;
  final bool light;
  final double fontSize;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final foreground = light ? AppColors.ink : AppColors.text;
    return Material(
      color: light ? AppColors.text : AppColors.surface,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 40 * scale,
            vertical: 20 * scale,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: fontSize * scale, color: foreground),
                SizedBox(width: 10 * scale),
              ],
              // Shrinks instead of overflowing in a narrow column.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: appText(
                      fontSize * scale,
                      weight: light ? 800 : 700,
                      color: foreground,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
