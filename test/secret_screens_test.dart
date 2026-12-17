import 'package:family_games/main.dart';
import 'package:family_games/player_names.dart';
import 'package:family_games/widgets/deal_page.dart';
import 'package:family_games/widgets/players_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> press(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

Future<void> open(WidgetTester tester, String title, String start) async {
  await tester.pumpWidget(const FamilyGamesApp());
  await press(tester, title);
  await press(tester, start);
}

/// What the TV is asked to do.
List<String> listenTv(WidgetTester tester) {
  final calls = <String>[];
  // Without an answer here, the cards stay face down.
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('family_games/secure'),
    (call) async => null,
  );
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('family_games/tv'),
    (call) async {
      calls.add(call.method);
      return null;
    },
  );
  return calls;
}

/// Every player holds the card, then hands the phone over.
Future<void> deal(
  WidgetTester tester,
  List<String> names,
  String done,
  List<String> tv,
) async {
  for (final (index, name) in names.indexed) {
    expect(find.text(name), findsOneWidget);
    expect(find.byType(RoleCard), findsNothing);
    // Nobody can hand the phone over before reading.
    expect(find.textContaining('Passer à'), findsNothing);
    expect(find.text(done), findsNothing);
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Garde le doigt appuyé')),
    );
    await tester.pump();
    expect(find.byType(RoleCard), findsOneWidget);
    expect(
      tv.lastIndexOf('show'),
      greaterThan(tv.lastIndexOf('hide')),
      reason: 'the TV is covered while a card is read',
    );
    await finger.up();
    await tester.pump();
    expect(find.byType(RoleCard), findsNothing);
    final last = index == names.length - 1;
    await press(tester, last ? done : 'Passer à ${names[index + 1]}');
  }
  expect(tv.last, 'hide');
}

void main() {
  setUp(() => PlayerNames.shared.save([]));

  for (final size in [const Size(1280, 800), const Size(844, 390)]) {
    void setSize(WidgetTester tester) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('a round of the impostor at $size', (tester) async {
      setSize(tester);
      final tv = listenTv(tester);
      await open(tester, "L'imposteur", 'Démarrer le jeu');
      await tester.enterText(find.byType(TextField).first, 'Léa');
      await press(tester, 'Distribuer les cartes');
      await deal(
        tester,
        ['Léa', 'Joueur 2', 'Joueur 3'],
        'Tout le monde a vu',
        tv,
      );

      // A forgotten word can be read again.
      await press(tester, 'Revoir ma carte');
      await press(tester, 'Joueur 2');
      await deal(tester, ['Joueur 2'], 'Reprendre la partie', tv);

      await press(tester, 'On vote');
      await press(tester, 'Léa');
      expect(find.textContaining("L'imposteur, c'était"), findsOneWidget);
      await press(tester, 'Manche suivante');
      expect(find.text('Garde le doigt appuyé'), findsOneWidget);
    });

    testWidgets('a case of the inquiry at $size', (tester) async {
      setSize(tester);
      final tv = listenTv(tester);
      await open(tester, 'Enquête', 'Démarrer');
      // The longest table: every page must hold ten names.
      while (find.text('Ajouter').evaluate().isNotEmpty) {
        await press(tester, 'Ajouter');
      }
      const most = PlayersPage.most;
      expect(find.byType(TextField), findsNWidgets(most));
      for (var i = 0; i < most; i++) {
        await tester.ensureVisible(find.byType(TextField).at(i));
        await tester.enterText(find.byType(TextField).at(i), 'Maximilien $i');
      }
      await press(tester, 'Distribuer les cartes');
      await deal(
        tester,
        [for (var i = 0; i < most; i++) 'Maximilien $i'],
        "Ouvrir l'enquête",
        tv,
      );
      for (var clue = 1; clue <= 3; clue++) {
        await press(tester, "Révéler l'indice $clue");
        expect(find.textContaining('Le coupable '), findsNWidgets(clue));
      }
      await press(tester, 'Accuser');
      await press(tester, 'Maximilien 3');
      expect(find.textContaining("Le coupable, c'était"), findsOneWidget);
      await press(tester, 'Changer les joueurs');
      expect(find.text('Qui joue ?'), findsOneWidget);
    });

    testWidgets('the car games speak at $size', (tester) async {
      setSize(tester);
      final said = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('family_games/voice'),
        (call) async {
          if (call.method == 'say') said.add(call.arguments as String);
          return true;
        },
      );
      await open(tester, 'En voiture', 'Démarrer le jeu');
      expect(said.single, startsWith('Devinette.'));
      await press(tester, 'Pause');
      await press(tester, 'Reprendre');
      await press(tester, 'Trouvé !');
      expect(said.last, startsWith('Bravo'));
      await press(tester, 'Devinette suivante');
      await press(tester, 'Pause');
    });
  }

  testWidgets('the players page works with the keyboard open', (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester, "L'imposteur", 'Démarrer le jeu');
    tester.view.viewInsets = const FakeViewPadding(bottom: 230);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Distribuer les cartes'));
    await tester.pumpAndSettle();
    expect(find.byType(DealPage), findsOneWidget);
  });
}
