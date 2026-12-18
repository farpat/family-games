import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../team.dart';
import 'riddles.dart';

/// The voice reads the clues by itself, so nobody has to look at the screen.
class RiddleGame extends ChangeNotifier {
  RiddleGame({required this.say, required this.silence, Random? random})
    : _random = random ?? Random();

  /// Time to think after each clue.
  static const thinking = Duration(seconds: 12);

  /// Done once the text is said. False when the phone has no voice.
  final Future<bool> Function(String text) say;
  final void Function() silence;

  final Random _random;
  final List<MapEntry<String, List<String>>> _deck = [];

  late String _answer;
  late List<String> _clues;
  Timer? _timer;

  /// Changes each time something else is said: the end of an old text must
  /// not start the clock.
  int _speech = 0;

  /// What the voice says last: a clue, or the answer at the end.
  String text = '';
  int index = 0;
  bool over = false;
  bool paused = false;

  /// True while the clock runs to the next clue: the screen shows it.
  bool counting = false;

  /// Changes each time the clock starts again.
  int get clock => _speech;

  /// False once the phone could not speak: someone reads the screen.
  bool hasVoice = true;

  final Map<Team, int> scores = {for (final team in Team.values) team: 0};

  int get clueCount => _clues.length;

  /// The clues said so far.
  List<String> get shownClues => _clues.take(index + 1).toList();

  /// Points for a team that finds now: fewer clues, more points.
  int get points => clueCount - index;

  void start() {
    // No riddle comes back before all the others.
    if (_deck.isEmpty) _deck.addAll([...riddleBank]..shuffle(_random));
    final MapEntry(key: answer, value: clues) = _deck.removeLast();
    _answer = answer;
    _clues = clues;
    index = 0;
    over = false;
    _play();
  }

  /// The next clue, without waiting for the clock.
  void skip() {
    if (over) return;
    if (index + 1 == clueCount) return _end('La réponse était : $_answer');
    index++;
    _play();
  }

  void found(Team team) {
    if (over) return;
    final won = points;
    scores[team] = scores[team]! + won;
    _end(
      'Bravo, ${team.name.toLowerCase()} ! C\'était : $_answer. '
      '${won == 1 ? 'Un point' : '$won points'}.',
    );
  }

  void pause() {
    if (over || paused) return;
    _speech++;
    _timer?.cancel();
    counting = false;
    paused = true;
    silence();
    notifyListeners();
  }

  /// Says the clue again.
  void resume() {
    if (!over) _play();
  }

  Future<void> _play() async {
    paused = false;
    text = _clues[index];
    final speech = await _speak(index == 0 ? 'Devinette. $text' : text);
    if (speech != _speech) return;
    _timer = Timer(thinking, skip);
    counting = true;
    notifyListeners();
  }

  void _end(String ending) {
    over = true;
    paused = false;
    text = ending;
    _speak(ending);
  }

  Future<int> _speak(String words) async {
    _timer?.cancel();
    counting = false;
    final speech = ++_speech;
    notifyListeners();
    final said = await say(words);
    if (speech == _speech && said != hasVoice) {
      hasVoice = said;
      notifyListeners();
    }
    return speech;
  }

  @override
  void dispose() {
    _speech++;
    _timer?.cancel();
    silence();
    super.dispose();
  }
}
