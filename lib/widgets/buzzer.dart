import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../games/team.dart';
import '../theme.dart';

/// A big round button. It reacts on finger down, not on release,
/// so the fastest team wins.
class Buzzer extends StatefulWidget {
  const Buzzer({
    super.key,
    required this.team,
    required this.onBuzz,
    required this.scale,
    this.countdown,
  });

  final Team team;
  final VoidCallback onBuzz;
  final double scale;

  /// Progress of the answer time, from 0 to 1, after this team buzzed.
  /// The buzzer then shows the seconds left instead of "BUZZ".
  final double? countdown;

  @override
  State<Buzzer> createState() => _BuzzerState();
}

class _BuzzerState extends State<Buzzer> {
  bool _pressed = false;

  void _press() {
    setState(() => _pressed = true);
    HapticFeedback.heavyImpact();
    widget.onBuzz();
  }

  void _release() => setState(() => _pressed = false);

  @override
  Widget build(BuildContext context) {
    final s = widget.scale;
    final team = widget.team;
    final countdown = widget.countdown;
    final Widget label;
    if (countdown == null) {
      label = Text(
        'BUZZ',
        style: appText(44 * s, weight: 800, color: team.onBuzzer),
      );
    } else {
      final secondsLeft = (3 * (1 - countdown)).ceil().clamp(0, 3);
      label = Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: EdgeInsets.all(14 * s),
            child: CircularProgressIndicator(
              value: 1 - countdown,
              strokeWidth: 12 * s,
              strokeCap: StrokeCap.round,
              color: team.onBuzzer,
              backgroundColor: team.buzzerShadow,
            ),
          ),
          Center(
            child: Text(
              '$secondsLeft',
              style: appText(
                110 * s,
                weight: 800,
                color: team.onBuzzer,
                height: 1,
              ),
            ),
          ),
        ],
      );
    }
    return Semantics(
      button: true,
      label: 'Buzzer, ${team.name}',
      onTap: widget.onBuzz,
      child: Listener(
        onPointerDown: (_) => _press(),
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _release(),
        child: AnimatedScale(
          scale: _pressed ? 0.94 : 1,
          duration: const Duration(milliseconds: 80),
          child: Container(
            width: 200 * s,
            height: 200 * s,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: team.buzzer,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.paper, width: 7 * s),
              boxShadow: [
                BoxShadow(color: team.buzzerShadow, offset: Offset(0, 10 * s)),
              ],
            ),
            child: label,
          ),
        ),
      ),
    );
  }
}
