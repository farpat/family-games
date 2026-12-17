import 'package:material_ui/material_ui.dart';

import '../games/game_info.dart';
import '../theme.dart';
import 'game_card.dart';
import 'menu_button.dart';

/// A full page of a game: the menu button and the name of the game on top,
/// the content in the middle, shrunk when the screen is small.
class TablePage extends StatelessWidget {
  const TablePage({
    super.key,
    required this.info,
    required this.child,
    this.asksToLeave = true,
    this.loss = 'La manche et les points seront perdus.',
    this.action,
    this.shrinks = true,
  });

  final GameInfo info;

  /// False when leaving loses nothing.
  final bool asksToLeave;
  final String loss;

  /// At the top right, in place of the name of the game.
  final Widget? action;

  /// False when the content scrolls by itself.
  final bool shrinks;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final s = scaleOf(context, designHeight: 600);
    final insets = MediaQuery.paddingOf(context);
    final side = insets.left > insets.right ? insets.left : insets.right;
    return Scaffold(
      body: GameTable(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            side + 40 * s,
            insets.top + 24 * s,
            side + 40 * s,
            insets.bottom + 24 * s,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  MenuButton(scale: s, hasScore: asksToLeave, loss: loss),
                  const Spacer(),
                  action ??
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(info.icon, size: 34 * s, color: info.color),
                          SizedBox(width: 12 * s),
                          Text(
                            info.title,
                            style: appText(28 * s, color: info.color),
                          ),
                        ],
                      ),
                ],
              ),
              SizedBox(height: 12 * s),
              Expanded(
                child: shrinks
                    ? Center(
                        child: FittedBox(fit: BoxFit.scaleDown, child: child),
                      )
                    : child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
