import 'package:family_games/games/riddle/riddle_game.dart';
import 'package:family_games/games/riddle/riddle_screen.dart';
import 'package:family_games/games/team.dart';
import 'package:family_games/words/secret_word.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final size in [const Size(1280, 800), const Size(844, 390)]) {
    testWidgets('the players correct a word heard wrong on $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('family_games/tv'),
        (call) async => null,
      );
      final game = RiddleGame(
        say: (_) async => true,
        silence: () {},
        listen: () => Future.delayed(const Duration(seconds: 1), () => ['qui']),
        freshRiddle: () => const SecretWord('Sport', 'Ski', [
          'Je glisse',
          'On me chausse',
          'Neige',
        ]),
      );
      addTearDown(game.dispose);
      await tester.pumpWidget(MaterialApp(home: RiddleScreen(game: game)));
      await tester.pump();

      game.buzz(Team.blue);
      await tester.pump();
      // Nobody has to speak: the buttons are there while the phone listens.
      expect(find.text('Raté'), findsOneWidget);
      expect(find.text('Voir la réponse'), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('« qui »'), findsOneWidget);
      expect(find.bySemanticsLabel('Mot faux'), findsOneWidget);
      expect(find.text('Répéter'), findsOneWidget);

      await tester.tap(find.text('Voir la réponse'));
      await tester.pump();
      expect(find.text('C\'était : Ski'), findsOneWidget);
      await tester.tap(find.text('Trouvé'));
      await tester.pump();
      expect(game.scores[Team.blue], 3);
      expect(tester.takeException(), isNull);
    });
  }
}
