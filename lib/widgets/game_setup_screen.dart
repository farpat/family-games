import 'package:material_ui/material_ui.dart';

import '../games/game_info.dart';
import '../theme.dart';
import '../words/word_stock.dart';
import 'block.dart';
import 'game_card.dart';
import 'menu_button.dart';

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
  names: [for (final seconds in choices) durationName(seconds)],
);

/// "30 s", "1 min", "1 min 30": the same words in every game.
String durationName(int seconds) {
  final minutes = seconds ~/ 60;
  final rest = seconds % 60;
  if (minutes == 0) return '$rest s';
  return rest == 0 ? '$minutes min' : '$minutes min $rest';
}

/// The first screen of every game: its card on the left, its settings and
/// the start button on the right.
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
  void initState() {
    super.initState();
    // The words are ready when the players press start.
    if (widget.info.words case final kind?) WordStock.shared.refill(kind);
  }

  @override
  Widget build(BuildContext context) {
    final s = scaleOf(context, designHeight: 600);
    final info = widget.info;
    final settings = widget.settings;
    final insets = MediaQuery.paddingOf(context);
    final side = insets.left > insets.right ? insets.left : insets.right;
    return Scaffold(
      body: GameTable(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            side + 48 * s,
            insets.top + 32 * s,
            side + 48 * s,
            insets.bottom + 32 * s,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: MenuButton(scale: s, asksToLeave: false),
                    ),
                    SizedBox(height: 20 * s),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: GameCard(info: info, scale: s * 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 48 * s),
              Expanded(
                flex: 3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (index, setting) in settings.indexed) ...[
                        if (index > 0) SizedBox(height: 32 * s),
                        Text(
                          setting.label,
                          style: appText(34 * s, weight: 800),
                        ),
                        SizedBox(height: 14 * s),
                        Row(
                          children: [
                            for (final value in setting.choices)
                              Padding(
                                padding: EdgeInsets.only(right: 12 * s),
                                child: Semantics(
                                  selected: value == _values[index],
                                  child: BlockButton(
                                    label: setting.nameOf(value),
                                    // Not by the color alone.
                                    icon: value == _values[index]
                                        ? Icons.check_rounded
                                        : null,
                                    color: value == _values[index]
                                        ? AppColors.paper
                                        : AppColors.wood,
                                    scale: s,
                                    onPressed: () =>
                                        setState(() => _values[index] = value),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                      SizedBox(height: 48 * s),
                      BlockButton(
                        label: 'Démarrer le jeu',
                        icon: Icons.play_arrow_rounded,
                        color: info.color,
                        fontSize: 38,
                        scale: s,
                        onPressed: _start,
                      ),
                    ],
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
