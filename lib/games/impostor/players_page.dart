import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../widgets/block.dart';
import '../../widgets/table_page.dart';
import '../game_info.dart';
import 'impostor_game.dart';

/// How many play and in how many tours, then who, in the order of the table:
/// the phone goes round in this order.
class PlayersPage extends StatefulWidget {
  const PlayersPage({
    super.key,
    required this.names,
    this.tours,
    required this.onStart,
  });

  /// As the players typed them last time, empty before the first game.
  final List<String> names;

  /// The tours of the last game, when the players chose them.
  final int? tours;

  /// The names come as typed, some empty. [chosenTours] is null when the
  /// players kept the advised number.
  final void Function(List<String> names, int tours, int? chosenTours) onStart;

  @override
  State<PlayersPage> createState() => _PlayersPageState();
}

class _PlayersPageState extends State<PlayersPage> {
  late final List<TextEditingController> _fields = [
    for (final name in _firstNames()) TextEditingController(text: name),
  ];

  late int? _chosenTours = widget.tours;

  List<int> get _tourChoices => ImpostorGame.tourChoices(_fields.length);

  int get _tours => _tourChoices.contains(_chosenTours)
      ? _chosenTours!
      : ImpostorGame.toursFor(_fields.length);

  List<String> _firstNames() => widget.names.isEmpty
      ? List.filled(ImpostorGame.usualPlayers, '')
      : widget.names;

  void _add() => setState(() => _fields.add(TextEditingController()));

  /// A field with no name goes first: a typed name is not lost for nothing.
  void _removeOne() => _remove(
    _fields.lastWhere(
      (field) => field.text.trim().isEmpty,
      orElse: () => _fields.last,
    ),
  );

  void _remove(TextEditingController field) {
    setState(() => _fields.remove(field));
    // The text field still holds it until the end of the frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => field.dispose());
  }

  void _start() {
    FocusManager.instance.primaryFocus?.unfocus();
    final typed = [for (final field in _fields) field.text.trim()];
    widget.onStart(typed, _tours, _chosenTours);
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
    final screen = MediaQuery.sizeOf(context);
    final buttonScale = scaleOf(context, designHeight: 600);
    // A tablet is taller than a phone: bigger there, still three in a row.
    final s = buttonScale * min(screen.height / (600 * buttonScale), 1.2);
    return TablePage(
      info: impostorInfo,
      asksToLeave: false,
      shrinks: false,
      // On top: the keyboard never hides it.
      action: BlockButton(
        label: 'Distribuer les cartes',
        icon: Icons.play_arrow_rounded,
        color: impostorInfo.color,
        fontSize: 26,
        scale: buttonScale,
        onPressed: _start,
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 96 * s,
              runSpacing: 16 * s,
              children: [
                _Setting(label: 'Joueurs', scale: s, child: _playerCount(s)),
                _Setting(label: 'Tours', scale: s, child: _tourCount(s)),
              ],
            ),
            SizedBox(height: 28 * s),
            Text(
              'Écrivez les prénoms, dans l\'ordre de la table.',
              textAlign: TextAlign.center,
              style: appText(24 * s, weight: 600, color: AppColors.muted),
            ),
            SizedBox(height: 16 * s),
            ConstrainedBox(
              // Four players: two and two, not three and one.
              constraints: BoxConstraints(
                maxWidth: _fields.length == 4 ? 700 * s : double.infinity,
              ),
              child: Wrap(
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
                      scale: s,
                      last: index == _fields.length - 1,
                      onRemove: _fields.length > ImpostorGame.fewestPlayers
                          ? () => _remove(field)
                          : null,
                    ),
                ],
              ),
            ),
            SizedBox(height: 12 * s),
          ],
        ),
      ),
    );
  }

  Widget _playerCount(double s) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _StepButton(
        sign: '-',
        label: 'Un joueur de moins',
        scale: s,
        onPressed: _fields.length > ImpostorGame.fewestPlayers
            ? _removeOne
            : null,
      ),
      SizedBox(
        width: 84 * s,
        child: Text(
          '${_fields.length}',
          textAlign: TextAlign.center,
          style: appText(48 * s, weight: 800, height: 1),
        ),
      ),
      _StepButton(
        sign: '+',
        label: 'Un joueur de plus',
        scale: s,
        onPressed: _fields.length < ImpostorGame.mostPlayers ? _add : null,
      ),
    ],
  );

  Widget _tourCount(double s) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12 * s,
    children: [
      for (final tours in _tourChoices)
        Semantics(
          selected: tours == _tours,
          child: BlockButton(
            label: '$tours',
            // Not by the color alone.
            icon: tours == _tours ? Icons.check_rounded : null,
            color: tours == _tours ? AppColors.paper : AppColors.wood,
            scale: s,
            onPressed: () => setState(() => _chosenTours = tours),
          ),
        ),
    ],
  );
}

class _Setting extends StatelessWidget {
  const _Setting({
    required this.label,
    required this.scale,
    required this.child,
  });

  final String label;
  final double scale;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: appText(34 * scale, weight: 800)),
      SizedBox(height: 10 * scale),
      child,
    ],
  );
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.sign,
    required this.label,
    required this.scale,
    required this.onPressed,
  });

  final String sign;

  /// Read by a screen reader.
  final String label;
  final double scale;

  /// Null at the limit: the button goes, its place stays.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Visibility.maintain(
    visible: onPressed != null,
    child: Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: BlockButton(
        label: sign,
        fontSize: 32,
        verticalPadding: 12,
        scale: scale,
        onPressed: onPressed ?? () {},
      ),
    ),
  );
}

class _NameField extends StatelessWidget {
  const _NameField({
    super.key,
    required this.controller,
    required this.number,
    required this.scale,
    required this.last,
    required this.onRemove,
  });

  final TextEditingController controller;

  /// The place of the player around the table, from 1.
  final int number;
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
              backgroundColor: impostorInfo.color,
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
              // An empty field goes with the minus button.
              ListenableBuilder(
                listenable: controller,
                builder: (context, cross) => Visibility(
                  visible: controller.text.trim().isNotEmpty,
                  child: cross!,
                ),
                child: IconButton(
                  tooltip: 'Retirer ce joueur',
                  onPressed: onRemove,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 30 * s,
                    color: AppColors.inkMuted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
