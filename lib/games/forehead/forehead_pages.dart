import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../sounds.dart';
import '../../theme.dart';
import '../../tilt.dart';
import '../../widgets/block.dart';
import '../../widgets/game_card.dart';
import '../../widgets/menu_button.dart';
import '../game_info.dart';
import '../turns/turn_game.dart';

/// Before the word: the player has time to put the phone on the forehead.
class ForeheadWait extends StatefulWidget {
  const ForeheadWait({super.key, required this.game, required this.scale});

  final TurnGame game;
  final double scale;

  @override
  State<ForeheadWait> createState() => _ForeheadWaitState();
}

class _ForeheadWaitState extends State<ForeheadWait> {
  late final Timer _timer;
  int _left = 5;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _count());
  }

  void _count() {
    if (_left == 1) {
      _timer.cancel();
      widget.game.start();
      return;
    }
    Sound.tick.play();
    setState(() => _left--);
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    return GameTable(
      color: widget.game.team.band,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(32 * s),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: MenuButton(scale: s, hasScore: widget.game.hasScore),
              ),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text(
                        'Pose le téléphone sur ton front',
                        style: appText(60 * s, weight: 800),
                      ),
                      SizedBox(height: 8 * s),
                      Text(
                        'Si le jeu est sur la télé, tourne-lui le dos',
                        style: appText(32 * s, weight: 600),
                      ),
                      Text(
                        '$_left',
                        style: appText(220 * s, weight: 800, height: 1.2),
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

/// The word, as big as the screen: the team reads it from the sofa and
/// answers the questions. When the team says "yes, that's it", the player
/// tilts the phone down; up gives up. The buttons do the same.
class ForeheadPlay extends StatefulWidget {
  const ForeheadPlay({
    super.key,
    required this.game,
    required this.clock,
    required this.scale,
  });

  final TurnGame game;

  /// From 0 to 1 during the turn.
  final Animation<double> clock;
  final double scale;

  @override
  State<ForeheadPlay> createState() => _ForeheadPlayState();
}

class _ForeheadPlayState extends State<ForeheadPlay> {
  late final StreamSubscription<TiltDirection> _tilt;

  @override
  void initState() {
    super.initState();
    _tilt = Tilt.events.listen((direction) {
      HapticFeedback.heavyImpact();
      switch (direction) {
        case TiltDirection.down:
          widget.game.foundWord();
        case TiltDirection.up:
          widget.game.timeUp();
      }
    });
  }

  @override
  void dispose() {
    _tilt.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final clock = widget.clock;
    final s = widget.scale;
    return PopScope(
      canPop: false,
      // The back arrow ends the turn, the scores stay.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) game.timeUp();
      },
      child: ColoredBox(
        color: game.team.band,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24 * s),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(32 * s),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 40 * s,
                  vertical: 20 * s,
                ),
                child: Column(
                  children: [
                    _Header(game: game, clock: clock, scale: s),
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          child: Text(
                            inTwoLines(game.word),
                            textAlign: TextAlign.center,
                            style: appText(
                              160 * s,
                              weight: 800,
                              color: AppColors.ink,
                              height: 1.05,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20 * s),
                    // In the middle, away from the hands on the edges.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        BlockButton(
                          label: 'Abandon',
                          icon: Icons.close_rounded,
                          fontSize: 30,
                          scale: s,
                          onPressed: game.timeUp,
                        ),
                        SizedBox(width: 64 * s),
                        BlockButton(
                          label: 'Trouvé, +1',
                          icon: Icons.check_rounded,
                          color: foreheadInfo.color,
                          fontSize: 30,
                          scale: s,
                          onPressed: game.foundWord,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The seconds left, big: the team reads them from the sofa.
class _Header extends StatelessWidget {
  const _Header({required this.game, required this.clock, required this.scale});

  final TurnGame game;
  final Animation<double> clock;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        AnimatedBuilder(
          animation: clock,
          builder: (context, _) {
            final left = (game.turnSeconds * (1 - clock.value)).ceil();
            return Text(
              '$left s',
              style: appText(
                72 * s,
                height: 1,
                weight: 800,
                color: left <= 5 ? AppColors.alert : AppColors.ink,
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Cuts a long word at the space nearest to its middle: it is drawn bigger.
String inTwoLines(String word) {
  if (word.length <= 10) return word;
  final spaces = [
    for (var i = 0; i < word.length; i++)
      if (word[i] == ' ') i,
  ];
  if (spaces.isEmpty) return word;
  final middle = word.length / 2;
  final cut = spaces.reduce(
    (a, b) => (a - middle).abs() <= (b - middle).abs() ? a : b,
  );
  return word.replaceRange(cut, cut + 1, '\n');
}
