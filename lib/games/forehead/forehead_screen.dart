import 'package:material_ui/material_ui.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../game_info.dart';
import '../turns/turn_game.dart';
import '../turns/turn_game_screen.dart';
import 'forehead_pages.dart';
import 'forehead_words.dart';

/// One player wears the phone on the forehead, the team explains the word.
class ForeheadScreen extends StatefulWidget {
  const ForeheadScreen({
    super.key,
    this.turnSeconds = 60,
    this.game,
    this.gravity,
  });

  /// Time of a turn, chosen on the setup screen.
  final int turnSeconds;

  /// Injected by tests.
  final TurnGame? game;

  /// Gravity across the screen. Injected by tests, the sensor otherwise.
  final Stream<double>? gravity;

  @override
  State<ForeheadScreen> createState() => _ForeheadScreenState();
}

class _ForeheadScreenState extends State<ForeheadScreen> {
  late final Stream<double> _gravity =
      widget.gravity ??
      accelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).map((event) => event.z);

  @override
  Widget build(BuildContext context) {
    return TurnGameScreen(
      info: foreheadInfo,
      bank: foreheadWords,
      turnSeconds: widget.turnSeconds,
      chainWords: true,
      // The player who guesses may look at the TV.
      showWord: true,
      themeForTeam: false,
      readyLabel: 'C\'est parti',
      secretPage: (context, game, scale) =>
          ForeheadWait(game: game, gravity: _gravity, scale: scale),
      playingPage: (context, game, clock, scale) => ForeheadPlay(
        game: game,
        clock: clock,
        gravity: _gravity,
        scale: scale,
      ),
      game: widget.game,
    );
  }
}
