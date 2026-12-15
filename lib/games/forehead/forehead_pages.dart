import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../sounds.dart';
import '../../theme.dart';
import '../../widgets/game_card.dart';
import '../../widgets/menu_button.dart';
import '../game_info.dart';
import '../turns/turn_game.dart';
import 'tilt_reader.dart';

const _foundColor = Color(0xFF1F6B4A);
const _passedColor = AppColors.wood;

/// Before the first word: the turn starts by itself once the phone is on the
/// forehead.
class ForeheadWait extends StatefulWidget {
  const ForeheadWait({
    super.key,
    required this.game,
    required this.gravity,
    required this.scale,
  });

  final TurnGame game;
  final Stream<double> gravity;
  final double scale;

  @override
  State<ForeheadWait> createState() => _ForeheadWaitState();
}

class _ForeheadWaitState extends State<ForeheadWait> {
  static const _seconds = 3;

  final _reader = TiltReader();
  late final StreamSubscription<double> _subscription;
  Timer? _timer;

  /// Null until the phone stands up.
  int? _left;

  @override
  void initState() {
    super.initState();
    // A device with no sensor sends an error: the page keeps its menu button.
    _subscription = widget.gravity.listen(_onGravity, onError: (_) {});
  }

  void _onGravity(double value) {
    _reader.read(value);
    if (_reader.upright == (_timer != null)) return;
    if (_reader.upright) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _count());
      setState(() => _left = _seconds);
      Sound.tick.play();
    } else {
      _timer?.cancel();
      _timer = null;
      setState(() => _left = null);
    }
  }

  void _count() {
    final left = _left! - 1;
    if (left == 0) {
      widget.game.start();
      return;
    }
    Sound.tick.play();
    setState(() => _left = left);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _subscription.cancel();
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
                      SizedBox(
                        height: 190 * s,
                        child: Center(
                          child: _left == null
                              ? Icon(
                                  foreheadInfo.icon,
                                  size: 130 * s,
                                  color: foreheadInfo.color,
                                )
                              : Text(
                                  '$_left',
                                  style: appText(
                                    150 * s,
                                    weight: 800,
                                    height: 1,
                                  ),
                                ),
                        ),
                      ),
                      Row(
                        children: [
                          _Hint(
                            icon: Icons.arrow_downward_rounded,
                            move: 'Penche vers le bas',
                            meaning: 'Trouvé',
                            color: _foundColor,
                            scale: s,
                          ),
                          SizedBox(width: 32 * s),
                          _Hint(
                            icon: Icons.arrow_upward_rounded,
                            move: 'Penche vers le haut',
                            meaning: 'Passer',
                            color: _passedColor,
                            scale: s,
                          ),
                        ],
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

class _Hint extends StatelessWidget {
  const _Hint({
    required this.icon,
    required this.move,
    required this.meaning,
    required this.color,
    required this.scale,
  });

  final IconData icon;
  final String move;
  final String meaning;
  final Color color;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 28 * s, vertical: 18 * s),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22 * s),
      ),
      child: Row(
        children: [
          Icon(icon, size: 56 * s, color: AppColors.text),
          SizedBox(width: 16 * s),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(meaning, style: appText(36 * s, weight: 800, height: 1.1)),
              Text(move, style: appText(26 * s, weight: 600)),
            ],
          ),
        ],
      ),
    );
  }
}

/// The word, as big as the screen: the team reads it from the sofa. Nothing
/// to touch, because the player holds the phone by its edges.
class ForeheadPlay extends StatefulWidget {
  const ForeheadPlay({
    super.key,
    required this.game,
    required this.clock,
    required this.gravity,
    required this.scale,
  });

  final TurnGame game;

  /// From 0 to 1 during the turn.
  final Animation<double> clock;
  final Stream<double> gravity;
  final double scale;

  @override
  State<ForeheadPlay> createState() => _ForeheadPlayState();
}

class _ForeheadPlayState extends State<ForeheadPlay> {
  final _reader = TiltReader();
  late final StreamSubscription<double> _subscription;

  /// The last move, shown until the phone stands up again.
  TiltMove? _move;

  @override
  void initState() {
    super.initState();
    _subscription = widget.gravity.listen(_onGravity, onError: (_) {});
  }

  void _onGravity(double value) {
    final move = _reader.read(value);
    if (move != null) {
      setState(() => _move = move);
      switch (move) {
        case TiltMove.found:
          widget.game.foundWord();
        case TiltMove.passed:
          widget.game.passWord();
          Sound.card.play();
      }
    } else if (_move != null && _reader.upright) {
      setState(() => _move = null);
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    final game = widget.game;
    return PopScope(
      canPop: false,
      // The back arrow ends the turn, the scores stay.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) game.timeUp();
      },
      child: switch (_move) {
        final move? => _MovePage(move: move, scale: s),
        null => ColoredBox(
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
                      _Header(game: game, clock: widget.clock, scale: s),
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
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      },
    );
  }
}

/// The words found, the theme and the seconds left.
class _Header extends StatelessWidget {
  const _Header({required this.game, required this.clock, required this.scale});

  final TurnGame game;
  final Animation<double> clock;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final found = game.foundThisTurn;
    return Row(
      children: [
        Expanded(
          child: Text(
            '$found trouvé${found > 1 ? 's' : ''}',
            style: appText(34 * s, weight: 800, color: AppColors.ink),
          ),
        ),
        Text(
          game.theme,
          style: appText(34 * s, weight: 600, color: AppColors.inkMuted),
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: clock,
            builder: (context, _) {
              final left = (game.turnSeconds * (1 - clock.value)).ceil();
              return Text(
                '$left s',
                textAlign: TextAlign.right,
                style: appText(
                  44 * s,
                  weight: 800,
                  color: left <= 5 ? AppColors.alert : AppColors.ink,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Fills the screen after a tilt, so that the team sees what was counted.
class _MovePage extends StatelessWidget {
  const _MovePage({required this.move, required this.scale});

  final TiltMove move;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    final (text, icon, color) = switch (move) {
      TiltMove.found => ('Trouvé !', Icons.check_rounded, _foundColor),
      TiltMove.passed => ('Passé', Icons.skip_next_rounded, _passedColor),
    };
    return ColoredBox(
      color: color,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              Icon(icon, size: 180 * s, color: AppColors.text),
              SizedBox(width: 24 * s),
              Text(text, style: appText(150 * s, weight: 800)),
            ],
          ),
        ),
      ),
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
