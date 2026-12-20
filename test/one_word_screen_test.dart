import 'package:family_games/games/one_word/one_word_game.dart';
import 'package:family_games/games/one_word/one_word_screen.dart';
import 'package:family_games/games/team.dart';
import 'package:family_games/words/secret_word.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final size in [const Size(1280, 800), const Size(844, 390)]) {
    testWidgets('a word goes from the deal to its result on $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final channel in ['secure', 'tv']) {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          MethodChannel('family_games/$channel'),
          (call) async => null,
        );
      }
      final game = OneWordGame(
        freshWord: () => const SecretWord('Lieu', 'Phare'),
      );
      addTearDown(game.dispose);

      await tester.pumpWidget(MaterialApp(home: OneWordScreen(game: game)));
      await tester.pump();

      // One player of each team holds a finger on the card.
      for (final next in ['Passer à ${Team.red.name}', 'On joue']) {
        final finger = await tester.startGesture(
          tester.getCenter(find.text('Garde le doigt appuyé')),
        );
        await tester.pump();
        expect(find.text('Phare'), findsOneWidget);
        await finger.up();
        await tester.pump();
        await tester.tap(find.text(next));
        await tester.pump();
      }

      expect(find.text('Phare'), findsNothing);
      await tester.tap(find.text('Indice interdit'));
      await tester.pump();
      expect(find.text('4 points'), findsOneWidget);
      expect(game.turn, Team.red);

      // A player who forgot the word sees it again.
      await tester.tap(find.text('Revoir le mot'));
      await tester.pump();
      await tester.tap(find.text(Team.red.name));
      await tester.pump();
      final finger = await tester.startGesture(
        tester.getCenter(find.text('Garde le doigt appuyé')),
      );
      await tester.pump();
      expect(find.text('Phare'), findsOneWidget);
      await finger.up();
      await tester.pump();
      await tester.tap(find.text('Reprendre la partie'));
      await tester.pump();
      expect(find.text('Phare'), findsNothing);

      // No ears in tests: the players judge.
      await tester.tap(find.text('Écouter la réponse'));
      await tester.pump();
      await tester.tap(find.text('Bonne réponse'));
      await tester.pump();
      expect(find.text('Phare'), findsOneWidget);
      expect(find.text('${Team.red.name} : +4 points'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
