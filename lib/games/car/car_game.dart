import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'car_content.dart';

/// The games of the trip, in the order of the setup screen.
enum CarMode {
  riddle(
    label: 'Devinettes',
    help: 'Trois indices, du plus dur au plus facile.',
    step: 'Indice',
    skip: 'Indice suivant',
    stop: 'Trouvé !',
    next: 'Devinette suivante',
    pause: Duration(seconds: 12),
  ),
  yesNo(
    label: 'Ni oui ni non',
    help: 'Un joueur répond à dix questions sans dire oui ni non.',
    step: 'Question',
    skip: 'Question suivante',
    stop: 'Perdu, il l\'a dit !',
    next: 'Joueur suivant',
    pause: Duration(seconds: 7),
  ),
  story(
    label: 'Histoire',
    help: 'Chacun continue l\'histoire avec la surprise imposée.',
    step: 'Tour',
    skip: 'Au suivant',
    stop: 'Fin de l\'histoire',
    next: 'Nouvelle histoire',
    pause: Duration(seconds: 25),
  );

  const CarMode({
    required this.label,
    required this.help,
    required this.step,
    required this.skip,
    required this.stop,
    required this.next,
    required this.pause,
  });

  final String label;
  final String help;
  final String step;
  final String skip;
  final String stop;
  final String next;

  /// Time to think or to talk after each line.
  final Duration pause;
}

/// What the voice says, line by line.
typedef CarRound = ({
  String intro,
  List<String> lines,

  /// Once every line is said.
  String ending,

  /// When the players stop before, after this many lines.
  String Function(int lines) stopped,
});

/// The voice leads the game by itself, so nobody has to look at the screen.
class CarGame extends ChangeNotifier {
  CarGame({
    required this.mode,
    required this.say,
    required this.silence,
    Random? random,
  }) : _random = random ?? Random();

  final CarMode mode;

  /// Done once the text is said. False when the phone has no voice.
  final Future<bool> Function(String text) say;
  final void Function() silence;

  final Random _random;
  final Map<Object, List<Object?>> _decks = {};

  late CarRound _round;
  Timer? _timer;

  /// Changes each time something else is said: the end of an old text must
  /// not start the clock.
  int _speech = 0;

  String text = '';
  int index = 0;
  bool over = false;
  bool paused = false;

  /// False once the phone could not speak: someone reads the screen.
  bool hasVoice = true;

  int get lineCount => _round.lines.length;

  void start() {
    _round = switch (mode) {
      CarMode.riddle => _riddle(),
      CarMode.yesNo => _yesNo(),
      CarMode.story => _story(),
    };
    index = 0;
    over = false;
    _play();
  }

  /// The next line, without waiting for the clock.
  void skip() {
    if (over) return;
    if (index + 1 == lineCount) return _end(_round.ending);
    index++;
    _play();
  }

  /// Found, lost, or the end of the story.
  void stop() {
    if (!over) _end(_round.stopped(index + 1));
  }

  void pause() {
    if (over || paused) return;
    _speech++;
    _timer?.cancel();
    paused = true;
    silence();
    notifyListeners();
  }

  /// Says the line again.
  void resume() {
    if (!over) _play();
  }

  Future<void> _play() async {
    paused = false;
    text = _round.lines[index];
    final speech = await _speak(index == 0 ? '${_round.intro} $text' : text);
    if (speech == _speech) _timer = Timer(mode.pause, skip);
  }

  void _end(String ending) {
    over = true;
    paused = false;
    text = ending;
    _speak(ending);
  }

  Future<int> _speak(String words) async {
    _timer?.cancel();
    final speech = ++_speech;
    notifyListeners();
    final said = await say(words);
    if (speech == _speech && said != hasVoice) {
      hasVoice = said;
      notifyListeners();
    }
    return speech;
  }

  CarRound _riddle() {
    final MapEntry(key: answer, value: clues) = _draw(riddleBank);
    return (
      intro: 'Devinette.',
      lines: clues,
      ending: 'La réponse était : $answer',
      stopped: (_) => 'Bravo ! C\'était : $answer',
    );
  }

  CarRound _yesNo() => (
    intro: 'Attention, ne dis ni oui, ni non.',
    lines: [for (var i = 0; i < 10; i++) _draw(yesNoQuestions)],
    ending: 'Bravo ! Tu as tenu les dix questions.',
    stopped: (lines) => lines == 1
        ? 'Perdu, dès la première question !'
        : 'Perdu, à la question $lines !',
  );

  CarRound _story() => (
    intro: 'Voici le début de l\'histoire.',
    lines: [
      _draw(storyStarts),
      for (var i = 0; i < 5; i++)
        'Au suivant ! Ajoute dans l\'histoire : ${_draw(storySurprises)}',
      'Dernier tour ! Trouve la fin de l\'histoire.',
    ],
    ending: 'Et voilà, l\'histoire est finie. Applaudissez !',
    stopped: (_) => 'Et voilà, l\'histoire est finie. Applaudissez !',
  );

  /// No card comes back before all the others.
  T _draw<T extends Object>(List<T> bank) {
    final deck = _decks.putIfAbsent(bank, () => []);
    if (deck.isEmpty) deck.addAll([...bank]..shuffle(_random));
    return deck.removeLast()! as T;
  }

  @override
  void dispose() {
    _speech++;
    _timer?.cancel();
    silence();
    super.dispose();
  }
}
