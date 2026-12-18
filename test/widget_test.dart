import 'dart:async';

import 'package:family_games/main.dart';
import 'package:family_games/menu_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The last cards of the menu are a swipe away.
Future<void> openGame(WidgetTester tester, String title) async {
  await tester.ensureVisible(find.text(title));
  await tester.pumpAndSettle();
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, leave) in <(String, Future<void> Function(WidgetTester))>[
    ('its button', (tester) => tester.tap(find.text('Quitter'))),
    ('the back arrow', (tester) => tester.binding.handlePopRoute()),
  ]) {
    testWidgets('the menu leaves the app with $name', (tester) async {
      final calls = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call.method);
          return null;
        },
      );
      await tester.pumpWidget(const FamilyGamesApp());
      calls.clear();
      await leave(tester);
      expect(calls, contains('SystemNavigator.pop'));
    });
  }

  for (final size in [const Size(1280, 800), const Size(844, 390)]) {
    testWidgets('menu opens the game at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const FamilyGamesApp());
      await openGame(tester, 'Deux lettres');
      // No setting for Deux lettres: only the start button.
      expect(find.text('Temps par tour'), findsNothing);
      await tester.tap(find.text('Démarrer'));
      await tester.pumpAndSettle();
      expect(find.text('BUZZ'), findsNWidgets(2));

      await tester.tap(find.text('BUZZ').first);
      // Not pumpAndSettle: it would wait for the end of the countdown.
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text("L'équipe bleue a buzzé"), findsOneWidget);

      // The countdown ends: the players still judge the word.
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Raté'));
      await tester.pumpAndSettle();
      expect(find.text("L'équipe bleue a buzzé"), findsNothing);
      expect(find.text('Manche 1'), findsOneWidget);

      await tester.tap(find.text('BUZZ').first);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Trouvé, +1'));
      await tester.pumpAndSettle();
      expect(find.text('Manche 2'), findsOneWidget);

      await tester.tap(find.text('Nouveau tirage'));
      await tester.pumpAndSettle();
      expect(find.text('Manche 3'), findsOneWidget);
    });

    testWidgets('Pendu plays a word at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const FamilyGamesApp());
      await openGame(tester, 'Pendu');
      await tester.tap(find.text('Démarrer'));
      await tester.pumpAndSettle();
      expect(find.text('Équipe bleue'), findsOneWidget);
      // The theme would make the word too easy.
      expect(find.textContaining('Thème'), findsNothing);

      await tester.tap(find.bySemanticsLabel('Z'));
      await tester.pump();
      await tester.tap(find.text('Mot dit, +1'));
      await tester.pumpAndSettle();
      expect(find.text("+1 pour l'équipe bleue"), findsOneWidget);

      await tester.tap(find.text("Au tour de l'équipe rouge"));
      await tester.pumpAndSettle();
      expect(find.text('Équipe rouge'), findsOneWidget);
      expect(find.text('8 erreurs possibles'), findsOneWidget);
    });

    testWidgets('Jeu de l\'oie plays a card at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const FamilyGamesApp());
      await openGame(tester, "Jeu de l'oie");
      await tester.tap(find.text('Démarrer le jeu'));
      await tester.pumpAndSettle();

      // Rolls until a pawn is on a card. The teams may go through geese and
      // wells before.
      for (var i = 0; i < 60; i++) {
        if (find.text('Action ou vérité ?').evaluate().isNotEmpty) break;
        // A lucky team can win without a card.
        final again = find.text('Nouvelle course');
        if (again.evaluate().isNotEmpty) {
          await tester.tap(again);
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text('Lancer le dé'));
        await tester.pump();
        expect(find.text('Lancer le dé'), findsNothing);
        for (var tick = 0; tick < 30; tick++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }
      await tester.tap(find.text('Vérité'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Vérité à'), findsOneWidget);
      await tester.tap(find.textContaining('Raté, recule de'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(RegExp(r'recule de \d cases')),
        findsOneWidget,
      );
      expect(find.text('Lancer le dé'), findsOneWidget);
    });

    for (final title in ['Mimes', 'Dessin à deviner', 'Tabou']) {
      testWidgets('$title plays a turn at $size', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(const FamilyGamesApp());
        await openGame(tester, title);
        final drawing = title == 'Dessin à deviner';
        await tester.tap(find.text(drawing ? '1 min' : '30 s'));
        await tester.pump();
        await tester.tap(find.text('Démarrer le jeu'));
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget);
        expect(find.text('Équipe bleue'), findsWidgets);

        final secureCalls = <String>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('family_games/secure'),
          (call) async {
            secureCalls.add(call.method);
            return null;
          },
        );

        // The word waits until the TV is covered.
        final covered = Completer<void>();
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('family_games/tv'),
          (call) => covered.future,
        );
        await tester.tap(find.text('Voir mon mot'));
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Changer de mot'), findsNothing);
        covered.complete();
        // The answer of the TV arrives, then the word is drawn.
        await tester.pump();
        await tester.pumpAndSettle();
        expect(find.text('Changer de mot'), findsOneWidget);

        secureCalls.clear();
        final tvCalls = <String>[];
        final tvThemes = <String>{};
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('family_games/tv'),
          (call) async {
            tvCalls.add(call.method);
            if (call.arguments case {'theme': final String theme}) {
              tvThemes.add(theme);
            }
            return null;
          },
        );

        await tester.tap(find.text("C'est parti"));
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Menu'), findsOneWidget);
        // The time chosen on the setup screen. The clock counts from its
        // first frame, so 1.5 s later it shows one second less.
        await tester.pump(const Duration(milliseconds: 1500));
        expect(find.text(drawing ? '59' : '29'), findsOneWidget);
        if (title != 'Dessin à deviner') {
          // The word stays on the phone, hidden from the TV, which gets
          // the clock. The drawing must show on the TV: the word is held.
          // Only Mimes shows the theme: elsewhere it would help too much.
          expect(
            find.textContaining('Thème :'),
            title == 'Mimes' ? findsOneWidget : findsNothing,
          );
          expect(find.text('Maintenir : mon mot'), findsNothing);
          expect(secureCalls, ['enable']);
          expect(tvCalls, everyElement('show'));
          expect(tvCalls, isNotEmpty);
          // The theme would help the team too much in Tabou.
          expect(tvThemes.single.isEmpty, title == 'Tabou');
        } else {
          // The TV shows the drawing.
          expect(secureCalls, ['disable']);
          expect(tvCalls, ['hide']);
          secureCalls.clear();
          tvCalls.clear();
          final peek = await tester.startGesture(
            tester.getCenter(find.text('Maintenir : mon mot')),
          );
          await tester.pump(const Duration(milliseconds: 100));
          expect(find.text('Mot affiché'), findsOneWidget);
          await peek.up();
          await tester.pump(const Duration(milliseconds: 100));
          expect(find.text('Maintenir : mon mot'), findsOneWidget);
          expect(secureCalls, ['enable', 'disable']);
          expect(tvCalls, ['show', 'hide']);
        }
        await tester.tap(find.text('Trouvé, +1'));
        if (title == 'Tabou') {
          // The turn goes on with a new word until the time is over.
          await tester.pump();
          expect(find.text('1 trouvé'), findsOneWidget);
          await tester.tap(find.text('Passer'));
          await tester.pump();
          expect(find.text('1 trouvé'), findsOneWidget);
          await tester.tap(find.text('Mot tabou dit'));
          await tester.pump();
          expect(find.text('1 trouvé'), findsOneWidget);
          await tester.pump(const Duration(seconds: 30));
          await tester.pumpAndSettle();
          expect(find.text("+1 pour l'équipe bleue"), findsOneWidget);
          expect(
            find.text("Mots tabous dits : +1 pour l'équipe rouge"),
            findsOneWidget,
          );
          // The TV mirrors the phone again for the result.
          expect(tvCalls.last, 'hide');
        } else {
          await tester.pumpAndSettle();
          expect(find.text('Trouvé ! +1'), findsOneWidget);
        }

        await tester.tap(find.text("Au tour de l'équipe rouge"));
        await tester.pumpAndSettle();
        expect(find.text('Équipe rouge'), findsWidgets);
        expect(find.text('Voir mon mot'), findsOneWidget);

        // A point was scored: the menu asks before leaving.
        await tester.tap(find.text('Menu'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continuer à jouer'));
        await tester.pumpAndSettle();
        expect(find.text('Voir mon mot'), findsOneWidget);

        await tester.tap(find.text('Menu'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Quitter'));
        await tester.pumpAndSettle();
        expect(find.byType(MenuScreen), findsOneWidget);
      });
    }
  }
}
