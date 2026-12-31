import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import '../widgets/clock_face.dart';
import '../widgets/game_card.dart';
import '../widgets/paper_card.dart';

/// The board on the TV, when the phone casts as a second screen: the team,
/// the theme and the clock, never the secret word.
class TvApp extends StatefulWidget {
  const TvApp({super.key});

  @override
  State<TvApp> createState() => _TvAppState();
}

class _TvAppState extends State<TvApp> {
  static const _channel = MethodChannel('family_games/tv_state');

  Map<Object?, Object?>? _state;

  @override
  void initState() {
    super.initState();
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'state') {
        setState(() => _state = call.arguments as Map<Object?, Object?>?);
      }
    });
    // The last state, sent before this engine was ready.
    _channel
        .invokeMethod<Map<Object?, Object?>>('ready')
        .then((state) {
          if (mounted && state != null) setState(() => _state ??= state);
        })
        .catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.feltShade,
        fontFamily: 'BricolageGrotesque',
      ),
      home: switch (_state) {
        final state? => _Board(state: state),
        null => const Scaffold(),
      },
    );
  }
}

class _Board extends StatelessWidget {
  const _Board({required this.state});

  final Map<Object?, Object?> state;

  @override
  Widget build(BuildContext context) {
    final s = scaleOf(context, designHeight: 600);
    final team = state['team']! as String;
    final playing = state['playing']! as bool;
    final seconds = state['seconds']! as int;
    final left = state['secondsLeft']! as int;
    final found = state['found']! as int;
    final theme = state['theme']! as String;
    return Scaffold(
      body: GameTable(
        color: Color(state['teamColor']! as int),
        child: Padding(
          padding: EdgeInsets.all(40 * s),
          // As big as the TV allows: it is read from the couch.
          child: SizedBox.expand(
            child: FittedBox(
              child: !playing
                  ? Column(
                      children: [
                        Text(team, style: appText(90 * s, weight: 800)),
                        SizedBox(height: 16 * s),
                        Text(
                          state['waiting']! as String,
                          style: appText(
                            52 * s,
                            weight: 600,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(end: left / seconds),
                          duration: const Duration(seconds: 1),
                          builder: (context, value, _) => ClockFace(
                            left: value,
                            secondsLeft: left,
                            size: 340 * s,
                          ),
                        ),
                        SizedBox(width: 72 * s),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              team,
                              style: theme.isEmpty
                                  ? appText(80 * s, weight: 800)
                                  : appText(60 * s, weight: 800),
                            ),
                            if (theme.isNotEmpty) ...[
                              SizedBox(height: 16 * s),
                              PaperCard(
                                scale: s,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 40 * s,
                                  vertical: 20 * s,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Thème',
                                      style: appText(
                                        32 * s,
                                        color: AppColors.inkMuted,
                                      ),
                                    ),
                                    Text(
                                      theme,
                                      style: appText(
                                        92 * s,
                                        weight: 800,
                                        height: 1.05,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            if (found >= 0) ...[
                              SizedBox(height: 24 * s),
                              Text(
                                '$found trouvé${found > 1 ? 's' : ''}',
                                style: appText(56 * s, weight: 800),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
