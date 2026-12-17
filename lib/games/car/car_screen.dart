import 'package:material_ui/material_ui.dart';

import '../../theme.dart';
import '../../voice.dart';
import '../../widgets/block.dart';
import '../../widgets/table_page.dart';
import '../game_info.dart';
import 'car_game.dart';

/// Everything is said aloud. A passenger has a few big buttons, the driver
/// only listens.
class CarScreen extends StatefulWidget {
  const CarScreen({super.key, required this.mode});

  final CarMode mode;

  @override
  State<CarScreen> createState() => _CarScreenState();
}

class _CarScreenState extends State<CarScreen> {
  late final CarGame _game = CarGame(
    mode: widget.mode,
    say: Voice.say,
    silence: Voice.stop,
  );

  /// The voice does not go on behind another app.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _game.pause);
    _game.start();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = scaleOf(context, designHeight: 600);
    return ListenableBuilder(
      listenable: _game,
      builder: (context, _) {
        final game = _game;
        final mode = game.mode;
        return TablePage(
          info: carInfo,
          asksToLeave: false,
          child: Column(
            children: [
              Text(
                game.over
                    ? mode.label
                    : '${mode.step} ${game.index + 1} sur ${game.lineCount}',
                style: appText(32 * s, color: carInfo.color),
              ),
              SizedBox(height: 10 * s),
              SizedBox(
                width: 1100 * s,
                height: 200 * s,
                child: Center(
                  child: Text(
                    game.text,
                    textAlign: TextAlign.center,
                    style: appText(50 * s, weight: 800, height: 1.2),
                  ),
                ),
              ),
              Text(
                game.hasVoice
                    ? mode.help
                    : 'Ce téléphone n\'a pas de voix française : un passager '
                          'lit à voix haute.',
                style: appText(26 * s, weight: 600, color: AppColors.muted),
              ),
              SizedBox(height: 28 * s),
              if (game.over)
                BlockButton(
                  label: mode.next,
                  icon: Icons.arrow_forward_rounded,
                  color: AppColors.paper,
                  fontSize: 42,
                  verticalPadding: 26,
                  scale: s,
                  onPressed: game.start,
                )
              else
                Row(
                  children: [
                    BlockButton(
                      label: game.paused ? 'Reprendre' : 'Pause',
                      icon: game.paused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                      fontSize: 32,
                      verticalPadding: 26,
                      scale: s,
                      onPressed: game.paused ? game.resume : game.pause,
                    ),
                    SizedBox(width: 20 * s),
                    BlockButton(
                      label: mode.skip,
                      icon: Icons.skip_next_rounded,
                      fontSize: 32,
                      verticalPadding: 26,
                      scale: s,
                      onPressed: game.skip,
                    ),
                    SizedBox(width: 20 * s),
                    BlockButton(
                      label: mode.stop,
                      color: AppColors.paper,
                      fontSize: 36,
                      verticalPadding: 26,
                      scale: s,
                      onPressed: game.stop,
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}
