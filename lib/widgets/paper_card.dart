import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A thick paper card on the table. The text on it is dark.
class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    required this.scale,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 26,
  });

  final double scale;
  final EdgeInsets padding;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final corners = BorderRadius.circular(radius * scale);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: corners,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            offset: Offset(0, 6 * scale),
            blurRadius: 10 * scale,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: corners,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
