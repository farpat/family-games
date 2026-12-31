import 'package:material_ui/material_ui.dart';

import '../games/game_info.dart';
import '../player_names.dart';
import '../theme.dart';
import 'block.dart';
import 'table_page.dart';

/// Who plays, in the order of the table: the phone goes round in this order.
class PlayersPage extends StatefulWidget {
  const PlayersPage({
    super.key,
    required this.info,
    required this.fewest,
    required this.onStart,
  });

  static const most = 10;

  final GameInfo info;

  /// With fewer players, the game makes no sense.
  final int fewest;
  final void Function(List<String> names) onStart;

  @override
  State<PlayersPage> createState() => _PlayersPageState();
}

class _PlayersPageState extends State<PlayersPage> {
  late final List<TextEditingController> _fields = [
    for (final name in _firstNames()) TextEditingController(text: name),
  ];

  List<String> _firstNames() {
    final saved = PlayerNames.shared.load();
    return [...saved, for (var i = saved.length; i < widget.fewest; i++) ''];
  }

  void _add() => setState(() => _fields.add(TextEditingController()));

  void _remove(TextEditingController field) {
    setState(() => _fields.remove(field));
    // The text field still holds it until the end of the frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => field.dispose());
  }

  void _start() {
    FocusManager.instance.primaryFocus?.unfocus();
    final typed = [for (final field in _fields) field.text.trim()];
    PlayerNames.shared.save(typed);
    widget.onStart(cleanNames(typed));
  }

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = scaleOf(context, designHeight: 600);
    return TablePage(
      info: widget.info,
      asksToLeave: false,
      shrinks: false,
      // On top: the keyboard never hides it.
      action: BlockButton(
        label: 'Distribuer les cartes',
        icon: Icons.play_arrow_rounded,
        color: widget.info.color,
        fontSize: 26,
        scale: s,
        onPressed: _start,
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Text('Qui joue ?', style: appText(48 * s, weight: 800)),
            SizedBox(height: 4 * s),
            Text(
              'Écrivez les prénoms, dans l\'ordre de la table.',
              textAlign: TextAlign.center,
              style: appText(24 * s, weight: 600, color: AppColors.muted),
            ),
            SizedBox(height: 20 * s),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 18 * s,
              runSpacing: 16 * s,
              children: [
                for (final (index, field) in _fields.indexed)
                  _NameField(
                    key: ObjectKey(field),
                    controller: field,
                    number: index + 1,
                    color: widget.info.color,
                    scale: s,
                    last: index == _fields.length - 1,
                    onRemove: _fields.length > widget.fewest
                        ? () => _remove(field)
                        : null,
                  ),
              ],
            ),
            if (_fields.length < PlayersPage.most) ...[
              SizedBox(height: 28 * s),
              BlockButton(
                label: 'Ajouter un joueur',
                icon: Icons.person_add_rounded,
                fontSize: 26,
                scale: s,
                onPressed: _add,
              ),
            ],
            // Room for the thickness of the button.
            SizedBox(height: 12 * s),
          ],
        ),
      ),
    );
  }
}

class _NameField extends StatelessWidget {
  const _NameField({
    super.key,
    required this.controller,
    required this.number,
    required this.color,
    required this.scale,
    required this.last,
    required this.onRemove,
  });

  final TextEditingController controller;

  /// The place of the player around the table, from 1.
  final int number;
  final Color color;
  final double scale;
  final bool last;

  /// Null when the game needs every player left.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Material(
      color: AppColors.paper,
      borderRadius: BorderRadius.circular(18 * s),
      child: SizedBox(
        width: 320 * s,
        height: 72 * s < 48 ? 48 : 72 * s,
        child: Row(
          children: [
            SizedBox(width: 12 * s),
            CircleAvatar(
              radius: 23 * s,
              backgroundColor: color,
              child: Text(
                '$number',
                semanticsLabel: 'Joueur $number',
                style: appText(
                  26 * s,
                  weight: 800,
                  color: AppColors.ink,
                  height: 1,
                ),
              ),
            ),
            SizedBox(width: 14 * s),
            Expanded(
              child: TextField(
                controller: controller,
                maxLength: 12,
                textCapitalization: TextCapitalization.words,
                textInputAction: last
                    ? TextInputAction.done
                    : TextInputAction.next,
                cursorColor: AppColors.ink,
                style: appText(28 * s, weight: 800, color: AppColors.ink),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  counterText: '',
                  hintText: 'Prénom',
                  hintStyle: appText(
                    28 * s,
                    weight: 600,
                    color: AppColors.inkMuted,
                  ),
                ),
              ),
            ),
            if (onRemove case final onRemove?)
              IconButton(
                tooltip: 'Retirer ce joueur',
                onPressed: onRemove,
                icon: Icon(
                  Icons.close_rounded,
                  size: 30 * s,
                  color: AppColors.inkMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
