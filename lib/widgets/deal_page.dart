import 'package:material_ui/material_ui.dart';

import '../games/game_info.dart';
import '../secret_screen.dart';
import '../sounds.dart';
import '../theme.dart';
import '../tv/tv_link.dart';
import 'block.dart';
import 'name_grid.dart';
import 'paper_card.dart';
import 'table_page.dart';
import 'word_card.dart';

/// Builds the secret card of a player.
typedef SecretCardBuilder = Widget Function(int player, double scale);

/// The phone goes from hand to hand. Each player holds a finger on the card
/// to read it: the card turns back as soon as the finger leaves, so the phone
/// is safe to hand over. Everybody makes the same gesture, whatever the card.
class DealPage extends StatefulWidget {
  const DealPage({
    super.key,
    required this.info,
    required this.names,
    required this.players,
    required this.cardOf,
    required this.onDone,
    required this.doneLabel,
    this.tvColor = AppColors.felt,
  });

  final GameInfo info;
  final List<String> names;

  /// Who reads a card, in this order.
  final List<int> players;
  final SecretCardBuilder cardOf;
  final VoidCallback onDone;

  /// The button after the last card.
  final String doneLabel;

  /// Background of the TV: the color of the team, when a team plays.
  final Color tvColor;

  @override
  State<DealPage> createState() => _DealPageState();
}

class _DealPageState extends State<DealPage> {
  int _turn = 0;
  bool _held = false;
  bool _seen = false;

  /// True once the TV shows its board: no card before that.
  bool _covered = false;

  int get _player => widget.players[_turn];
  bool get _last => _turn == widget.players.length - 1;

  TvState get _board => (
    team: widget.names[_player],
    teamColor: widget.tvColor.toARGB32(),
    theme: '',
    secondsLeft: 0,
    seconds: 1,
    found: -1,
    playing: false,
    waiting: 'regarde sa carte en secret…',
  );

  @override
  void initState() {
    super.initState();
    _cover();
  }

  Future<void> _cover() async {
    await SecretScreen.cover(_board);
    if (!mounted) return;
    setState(() {
      _covered = true;
      _seen = _held;
    });
  }

  void _hold() {
    if (_covered) Sound.card.play();
    setState(() {
      _held = true;
      _seen = _seen || _covered;
    });
  }

  void _release() => setState(() => _held = false);

  void _next() {
    if (_last) return widget.onDone();
    setState(() {
      _turn++;
      _seen = false;
    });
    TvLink.show(_board);
  }

  @override
  void dispose() {
    SecretScreen.uncover();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = scaleOf(context, designHeight: 600);
    final name = widget.names[_player];
    final shown = _held && _covered;
    return TablePage(
      info: widget.info,
      child: SizedBox(
        width: 1140 * s,
        height: 450 * s,
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Le téléphone est pour',
                    style: appText(28 * s, color: AppColors.muted),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      name,
                      style: appText(76 * s, weight: 800, height: 1.1),
                    ),
                  ),
                  SizedBox(height: 8 * s),
                  Text(
                    _seen && !_held
                        ? 'Ta carte est cachée, tu peux passer le téléphone.'
                        : 'Cache l\'écran des autres, puis garde le doigt sur '
                              'la carte.',
                    style: appText(
                      26 * s,
                      weight: 600,
                      color: widget.info.color,
                      height: 1.25,
                    ),
                  ),
                  SizedBox(height: 24 * s),
                  // Keeps its place: the card does not move.
                  SizedBox(
                    height: 100 * s,
                    child: _seen && !_held
                        ? Align(
                            alignment: Alignment.topLeft,
                            child: BlockButton(
                              label: _last
                                  ? widget.doneLabel
                                  : 'Passer à ${widget.names[widget.players[_turn + 1]]}',
                              icon: Icons.arrow_forward_rounded,
                              color: AppColors.paper,
                              fontSize: 28,
                              scale: s,
                              onPressed: _next,
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
            SizedBox(width: 32 * s),
            Expanded(
              flex: 6,
              child: Semantics(
                button: true,
                label: 'Garder le doigt appuyé pour voir la carte',
                // A screen reader cannot hold: one tap shows the card, another
                // hides it.
                onTap: _held ? _release : _hold,
                // A Listener reacts at once, a tap gesture waits 100 ms.
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (_) => _hold(),
                  onPointerUp: (_) => _release(),
                  onPointerCancel: (_) => _release(),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: shown
                          ? widget.cardOf(_player, s)
                          : Column(
                              children: [
                                CardBack(info: widget.info, scale: s * 1.15),
                                SizedBox(height: 10 * s),
                                Text(
                                  'Garde le doigt appuyé',
                                  style: appText(28 * s, weight: 800),
                                ),
                              ],
                            ),
                    ),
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

/// A player has forgotten the card: their name, then the card again.
class PeekPage extends StatefulWidget {
  const PeekPage({
    super.key,
    required this.info,
    required this.names,
    required this.cardOf,
    required this.onDone,
  });

  final GameInfo info;
  final List<String> names;
  final SecretCardBuilder cardOf;
  final VoidCallback onDone;

  @override
  State<PeekPage> createState() => _PeekPageState();
}

class _PeekPageState extends State<PeekPage> {
  int? _player;

  @override
  Widget build(BuildContext context) {
    if (_player case final player?) {
      return DealPage(
        info: widget.info,
        names: widget.names,
        players: [player],
        cardOf: widget.cardOf,
        doneLabel: 'Reprendre la partie',
        onDone: widget.onDone,
      );
    }
    final s = scaleOf(context, designHeight: 600);
    return TablePage(
      info: widget.info,
      child: Column(
        children: [
          Text(
            'Qui veut revoir sa carte ?',
            style: appText(48 * s, weight: 800),
          ),
          SizedBox(height: 28 * s),
          NameGrid(
            names: widget.names,
            scale: s,
            onPick: (player) => setState(() => _player = player),
          ),
          SizedBox(height: 28 * s),
          BlockButton(
            label: 'Retour',
            icon: Icons.arrow_back_rounded,
            scale: s,
            onPressed: widget.onDone,
          ),
        ],
      ),
    );
  }
}

/// A secret card: a coloured band with who you are, then the details.
class RoleCard extends StatelessWidget {
  const RoleCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.scale,
    required this.children,
  });

  final String title;
  final IconData icon;
  final Color color;
  final double scale;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final s = scale;
    return PaperCard(
      scale: s,
      child: SizedBox(
        width: 620 * s,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              color: color,
              padding: EdgeInsets.symmetric(
                horizontal: 24 * s,
                vertical: 12 * s,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 36 * s, color: AppColors.ink),
                  SizedBox(width: 12 * s),
                  Text(
                    title,
                    style: appText(34 * s, weight: 800, color: AppColors.ink),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(32 * s, 20 * s, 32 * s, 24 * s),
              child: Column(children: children),
            ),
          ],
        ),
      ),
    );
  }
}
