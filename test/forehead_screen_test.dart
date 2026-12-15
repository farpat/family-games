import 'package:family_games/games/forehead/forehead_pages.dart';
import 'package:family_games/games/forehead/forehead_screen.dart';
import 'package:family_games/games/forehead/forehead_words.dart';
import 'package:family_games/games/team.dart';
import 'package:family_games/games/turns/turn_game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final (name, size, button, score) in [
    ('found', const Size(1280, 800), 'Trouvé, +1', 1),
    ('given up', const Size(844, 390), 'Abandon', 0),
    ('left with the back arrow', const Size(844, 390), null, 0),
  ]) {
    testWidgets('a word on the forehead is $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final hidingCalls = <String>[];
      for (final channel in ['secure', 'tv']) {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          MethodChannel('family_games/$channel'),
          (call) async {
            if (call.method case 'show' || 'enable') {
              hidingCalls.add(call.method);
            }
            return null;
          },
        );
      }
      final game = TurnGame(bank: foreheadWords);
      addTearDown(game.dispose);

      await tester.pumpWidget(MaterialApp(home: ForeheadScreen(game: game)));
      await tester.tap(find.text("C'est parti"));
      // The word stays hidden while the phone goes to the forehead.
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Pose le téléphone sur ton front'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Répondez par oui ou par non'), findsOneWidget);
      // The team reads the word on the TV: nothing hides the phone.
      expect(hidingCalls, isEmpty);

      if (button != null) {
        await tester.tap(find.text(button));
      } else {
        await tester.binding.handlePopRoute();
      }
      await tester.pumpAndSettle();
      expect(game.phase, TurnPhase.result);
      expect(game.scoreOf(Team.blue), score);
      expect(find.textContaining(game.word), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.text('Quitter la partie ?'),
        score > 0 ? findsOneWidget : findsNothing,
      );
    });
  }

  for (final (word, lines) in [
    ('Girafe', 'Girafe'),
    ('Le Père Noël', 'Le Père\nNoël'),
    ('Le Petit Chaperon rouge', 'Le Petit\nChaperon rouge'),
    ('Trottinette', 'Trottinette'),
  ]) {
    test('"$word" is cut to be bigger', () => expect(inTwoLines(word), lines));
  }
}
