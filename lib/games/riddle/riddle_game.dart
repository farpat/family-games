import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../words/played_cards.dart';
import '../../words/secret_word.dart';
import '../team.dart';
import 'answer_match.dart';
import 'riddles.dart';

/// The voice reads the clues by itself, so nobody has to look at the screen.
class RiddleGame extends ChangeNotifier {
  RiddleGame({
    required this.say,
    required this.silence,
    this.listen = _deaf,
    this.freshRiddle,
    PlayedCards? played,
    Random? random,
  }) : _played = played ?? PlayedCards(),
       _random = random ?? Random();

  /// A new riddle of the AI: its theme, its answer and its clues. Null: the
  /// bank.
  final SecretWord? Function()? freshRiddle;

  static Future<List<String>?> _deaf() async => null;

  /// What the phone heard after a buzz, best guess first. Null: nothing.
  final Future<List<String>?> Function() listen;

  /// Time to think after each clue.
  static const thinking = Duration(seconds: 12);

  /// Done once the text is said. False when the phone has no voice.
  final Future<bool> Function(String text) say;
  final void Function() silence;

  final Random _random;

  /// The cards already played, this evening or before.
  final PlayedCards _played;

  /// Shown on the screen: it helps without giving the answer.
  late String theme;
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

  /// The team that buzzed, while its answer is heard or judged.
  Team? buzzed;

  /// The team that just answered wrong: it waits until the other team
  /// buzzes, so it cannot try answer after answer.
  Team? lockedOut;

  /// True when [team] can buzz now.
  bool canBuzz(Team team) => !over && buzzed == null && lockedOut != team;

  /// True while the phone listens to the answer.
  bool listening = false;

  /// Wrong answers heard by the phone, for the screen to play a sound.
  int wrongs = 0;

  /// True once the answer is shown, for the players to judge.
  bool revealed = false;

  String get answer => _answer;

  int get clueCount => _clues.length;

  /// The clues said so far.
  List<String> get shownClues => _clues.take(index + 1).toList();

  /// Points for a team that finds now: fewer clues, more points.
  int get points => clueCount - index;

  void start() {
    final SecretWord riddle =
        freshRiddle?.call() ??
        _played.draw(
          riddleBank,
          nameOf: (riddle) => riddle.word,
          random: _random,
        );
    _played.add(riddle.word);
    theme = riddle.theme;
    _answer = riddle.word;
    _clues = riddle.forbidden;
    index = 0;
    over = false;
    lockedOut = null;
    _play();
  }

  /// The next clue, without waiting for the clock.
  void skip() {
    if (over || buzzed != null) return;
    if (index + 1 == clueCount) return _end('La réponse était : $_answer');
    index++;
    _play();
  }

  /// A team buzzes: the clock and the voice stop, and the phone listens.
  void buzz(Team team) {
    if (!canBuzz(team)) return;
    lockedOut = null;
    _speech++;
    _timer?.cancel();
    counting = false;
    paused = false;
    silence();
    buzzed = team;
    _hear();
  }

  /// The phone listens again, after it heard nothing or something wrong.
  void listenAgain() {
    if (buzzed == null || listening || revealed) return;
    _hear();
  }

  Future<void> _hear() async {
    final team = buzzed!;
    listening = true;
    notifyListeners();
    final speech = _speech;
    final sentences = await listen();
    if (speech != _speech || buzzed != team) return;
    listening = false;
    if (sentences != null && saysAnswer(_answer, sentences)) {
      return found(team);
    }
    final guess = sentences?.firstOrNull ?? '';
    if (guess.isEmpty) return notifyListeners();
    // A wrong answer: the game goes on by itself, for both teams.
    wrongs++;
    lockedOut = team;
    _clearBuzz();
    _play(before: 'Non, pas « $guess ». ');
  }

  /// The answer was wrong: the clue is said again and the game goes on.
  void miss() {
    if (buzzed == null || revealed) return;
    lockedOut = buzzed;
    _clearBuzz();
    _play();
  }

  /// Shows the answer: the players judge what the phone did not get.
  void reveal() {
    if (buzzed == null || listening) return;
    revealed = true;
    notifyListeners();
  }

  void judge({required bool right}) {
    final team = buzzed;
    if (team == null || !revealed) return;
    if (right) return found(team);
    _end('La réponse était : $_answer');
  }

  void _clearBuzz() {
    _speech++;
    buzzed = null;
    listening = false;
    revealed = false;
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
    if (over || paused || buzzed != null) return;
    _speech++;
    _timer?.cancel();
    counting = false;
    paused = true;
    silence();
    notifyListeners();
  }

  /// Says the clue again.
  void resume() {
    if (!over && buzzed == null) _play();
  }

  Future<void> _play({String before = ''}) async {
    paused = false;
    text = _clues[index];
    final clue = index == 0 && before.isEmpty
        ? 'Devinette, thème : $theme. $text'
        : text;
    final speech = await _speak('$before$clue');
    if (speech != _speech) return;
    _timer = Timer(thinking, skip);
    counting = true;
    notifyListeners();
  }

  void _end(String ending) {
    _clearBuzz();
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
