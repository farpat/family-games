import 'dart:async';

import 'package:family_games/games/forehead/forehead_screen.dart';
import 'package:family_games/games/forehead/forehead_words.dart';
import 'package:family_games/games/turns/turn_game.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final size in [const Size(1280, 800), const Size(844, 390)]) {
    testWidgets('a full turn on the forehead at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final tvCalls = <String>[];
      for (final channel in ['secure', 'tv']) {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          MethodChannel('family_games/$channel'),
          (call) async {
            if (channel == 'tv') tvCalls.add(call.method);
            return null;
          },
        );
      }
      final gravity = StreamController<double>.broadcast();
      addTearDown(gravity.close);
      final game = TurnGame(
        bank: foreheadWords,
        turnSeconds: 30,
        chainWords: true,
      );
      addTearDown(game.dispose);

      /// The phone stays half a second in a position.
      Future<void> hold(double position) async {
        for (var i = 0; i < 25; i++) {
          gravity.add(position);
          await tester.pump(const Duration(milliseconds: 20));
        }
      }

      await tester.pumpWidget(
        MaterialApp(
          home: ForeheadScreen(game: game, gravity: gravity.stream),
        ),
      );
      await tester.tap(find.text("C'est parti"));
      await tester.pumpAndSettle();
      await hold(8);
      expect(find.text('Pose le téléphone sur ton front'), findsOneWidget);

      // The player takes the phone down again: the count starts over.
      await hold(0);
      expect(find.text('3'), findsOneWidget);
      await hold(8);
      expect(find.text('3'), findsNothing);
      await hold(0);
      await tester.pump(const Duration(seconds: 3));
      expect(game.phase, TurnPhase.playing);
      expect(find.text('0 trouvé'), findsOneWidget);

      await hold(0);
      await hold(-9);
      expect(find.text('Trouvé !'), findsOneWidget);
      await hold(0);
      expect(find.text('1 trouvé'), findsOneWidget);
      await hold(9);
      expect(find.text('Passé'), findsOneWidget);
      await hold(0);
      expect(find.text('1 trouvé'), findsOneWidget);

      // The player may look at the TV: it is covered for the whole turn.
      expect(tvCalls.toSet(), {'show'});

      // The back arrow ends the turn but keeps the score.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text("+1 pour l'équipe bleue"), findsOneWidget);

      // Then it asks before leaving.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Quitter la partie ?'), findsOneWidget);
    });
  }
}
