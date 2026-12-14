import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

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
        scaffoldBackgroundColor: AppColors.background,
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
    final hurry = left <= 10;
    return Scaffold(
      backgroundColor: Color(state['teamColor']! as int),
      body: Padding(
        padding: EdgeInsets.all(40 * s),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: !playing
                ? Column(
                    children: [
                      Text(team, style: appText(90 * s, weight: 800)),
                      SizedBox(height: 16 * s),
                      Text(
                        'Le joueur lit son mot…',
                        style: appText(44 * s, color: AppColors.muted),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      SizedBox(
                        width: 320 * s,
                        height: 320 * s,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            TweenAnimationBuilder<double>(
                              tween: Tween(end: left / seconds),
                              duration: const Duration(seconds: 1),
                              builder: (context, value, _) =>
                                  CircularProgressIndicator(
                                    value: value,
                                    strokeWidth: 22 * s,
                                    strokeCap: StrokeCap.round,
                                    color: hurry
                                        ? const Color(0xFFE89A9F)
                                        : AppColors.text,
                                    backgroundColor: AppColors.text.withValues(
                                      alpha: 0.12,
                                    ),
                                  ),
                            ),
                            Center(
                              child: Text(
                                '$left',
                                style: appText(140 * s, weight: 800, height: 1),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 72 * s),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(team, style: appText(40 * s)),
                          SizedBox(height: 16 * s),
                          Text(
                            'THÈME',
                            style: appText(
                              28 * s,
                              color: AppColors.muted,
                              letterSpacing: 4 * s,
                            ),
                          ),
                          Text(
                            state['theme']! as String,
                            style: appText(100 * s, weight: 800, height: 1.05),
                          ),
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
    );
  }
}
