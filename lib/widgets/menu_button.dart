import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'block.dart';

/// Back to the game list. Asks first when leaving loses something, so
/// that a wrong tap does not lose the game.
class MenuButton extends StatelessWidget {
  const MenuButton({
    super.key,
    required this.scale,
    required this.asksToLeave,
    this.loss = scoresLoss,
  });

  static const scoresLoss = 'Les scores seront perdus.';

  final double scale;

  /// False when leaving loses nothing.
  final bool asksToLeave;

  /// What leaving costs, under the question.
  final String loss;

  Future<void> _leave(BuildContext context) async {
    final navigator = Navigator.of(context);
    if (asksToLeave && !await _confirm(context)) return;
    navigator.pop();
  }

  Future<bool> _confirm(BuildContext context) async {
    final s = scale;
    final leave = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      // The game behind is blurred, so the question stands out.
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Dialog(
          backgroundColor: AppColors.paper,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32 * s),
          ),
          child: Padding(
            padding: EdgeInsets.all(40 * s),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Quitter la partie ?',
                  style: appText(44 * s, weight: 800, color: AppColors.ink),
                ),
                SizedBox(height: 8 * s),
                Text(
                  loss,
                  style: appText(
                    26 * s,
                    weight: 500,
                    color: AppColors.inkMuted,
                  ),
                ),
                SizedBox(height: 32 * s),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BlockButton(
                      label: 'Continuer à jouer',
                      color: AppColors.peach,
                      fontSize: 26,
                      scale: s,
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                    SizedBox(width: 20 * s),
                    BlockButton(
                      label: 'Quitter',
                      fontSize: 26,
                      scale: s,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return leave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !asksToLeave,
      // The back arrow of the phone asks the same question.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(context);
      },
      child: BlockButton(
        label: 'Menu',
        icon: Icons.arrow_back_rounded,
        fontSize: 22,
        scale: scale,
        onPressed: () => _leave(context),
      ),
    );
  }
}
