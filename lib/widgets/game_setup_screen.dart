import 'package:material_ui/material_ui.dart';

import '../games/game_info.dart';
import '../theme.dart';
import 'menu_button.dart';
import 'pill_button.dart';

/// A number the players choose before the game, such as the time of a turn.
class GameSetting {
  const GameSetting({
    required this.label,
    required this.choices,
    required this.initial,
    this.unit = '',
    this.names,
  });

  final String label;
  final List<int> choices;
  final int initial;

  /// Written after the number, such as " s".
  final String unit;

  /// Words shown instead of the numbers, in the order of [choices].
  final List<String>? names;

  String nameOf(int value) => names?[choices.indexOf(value)] ?? '$value$unit';
}

/// The time of a turn, in seconds.
GameSetting timeSetting({
  required int initial,
  List<int> choices = const [30, 60, 90, 120],
}) => GameSetting(
  label: 'Temps par tour',
  choices: choices,
  initial: initial,
  unit: ' s',
);

/// The first screen of every game: its name, its settings, then start.
class GameSetupScreen extends StatefulWidget {
  const GameSetupScreen({
    super.key,
    required this.info,
    required this.start,
    this.settings = const [],
  });

  final GameInfo info;

  /// Empty when the game has nothing to set.
  final List<GameSetting> settings;

  /// The game, with the chosen values in the order of [settings].
  final Widget Function(List<int> values) start;

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  late final List<int> _values = [
    for (final setting in widget.settings) setting.initial,
  ];

  void _start() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => widget.start(_values)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = scaleOf(context, designHeight: 600);
    final info = widget.info;
    final settings = widget.settings;
    final insets = MediaQuery.paddingOf(context);
    final side = insets.left > insets.right ? insets.left : insets.right;
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          side + 48 * s,
          insets.top + 32 * s,
          side + 48 * s,
          insets.bottom + 32 * s,
        ),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: MenuButton(scale: s, hasScore: false),
            ),
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Container(
                        width: 128 * s,
                        height: 128 * s,
                        decoration: BoxDecoration(
                          color: info.color,
                          borderRadius: BorderRadius.circular(32 * s),
                        ),
                        child: Icon(
                          info.icon,
                          size: 80 * s,
                          color: const Color(0xFF1C1F2B),
                        ),
                      ),
                      SizedBox(height: 20 * s),
                      Text(
                        info.title,
                        style: appText(
                          80 * s,
                          weight: 800,
                          height: 1,
                          color: info.color,
                        ),
                      ),
                      SizedBox(height: 10 * s),
                      Text(
                        info.description,
                        style: appText(
                          30 * s,
                          weight: 500,
                          color: AppColors.muted,
                        ),
                      ),
                      if (settings.isNotEmpty) SizedBox(height: 20 * s),
                      for (final (index, setting) in settings.indexed)
                        Padding(
                          padding: EdgeInsets.only(top: 16 * s),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                setting.label,
                                style: appText(26 * s, weight: 600),
                              ),
                              SizedBox(width: 12 * s),
                              for (final value in setting.choices)
                                Padding(
                                  padding: EdgeInsets.only(left: 10 * s),
                                  child: PillButton(
                                    label: setting.nameOf(value),
                                    light: value == _values[index],
                                    fontSize: 24,
                                    scale: s,
                                    onPressed: () =>
                                        setState(() => _values[index] = value),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      SizedBox(height: 40 * s),
                      PillButton(
                        label: settings.isEmpty
                            ? 'Démarrer'
                            : 'Démarrer le jeu',
                        icon: Icons.play_arrow_rounded,
                        light: true,
                        fontSize: 34,
                        scale: s,
                        onPressed: _start,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
