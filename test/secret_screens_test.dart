import 'dart:math';

import 'package:family_games/games/impostor/impostor_screen.dart';
import 'package:family_games/main.dart';
import 'package:family_games/player_names.dart';
import 'package:family_games/widgets/deal_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> press(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// A game with no setting opens at once, with no start button.
Future<void> open(WidgetTester tester, String title) async {
  await tester.pumpWidget(const FamilyGamesApp());
  await press(tester, title);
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
      await open(tester, "L'imposteur");
      await tester.enterText(find.byType(TextField).first, 'Léa');
      // An empty field goes, never the typed name.
      await press(tester, '-');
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

    testWidgets('a wrong vote gives another tour at $size', (tester) async {
      setSize(tester);
      final tv = listenTv(tester);
      await tester.pumpWidget(
        MaterialApp(home: ImpostorScreen(random: Random(1))),
      );
      await press(tester, 'Distribuer les cartes');
      await deal(
        tester,
        [for (var i = 1; i <= 4; i++) 'Joueur $i'],
        'Tout le monde a vu',
        tv,
      );

      // The seed says who the impostor is: Joueur 1 is not.
      expect(find.text('Tour 1 sur 2'), findsOneWidget);
      await press(tester, 'On vote');
      await press(tester, 'Joueur 1');
      expect(find.text("Raté, ce n'était pas Joueur 1 !"), findsOneWidget);
      await press(tester, 'Tour suivant');
      expect(find.text('Dernier tour'), findsOneWidget);
      await press(tester, 'On vote');
      expect(find.text('Joueur 1'), findsNothing);
      await press(tester, 'Joueur 2');
      expect(find.textContaining("L'imposteur, c'était"), findsOneWidget);
    });

    testWidgets('the riddles speak at $size', (tester) async {
      setSize(tester);
      final said = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('family_games/voice'),
        (call) async {
          if (call.method == 'say') said.add(call.arguments as String);
          return true;
        },
      );
      // The phone hears nothing.
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('family_games/ears'),
        (call) async => null,
      );
      // Not pumpAndSettle: the bar of the clock runs, and the clues would
      // pass by themselves.
      Future<void> tap(Finder button) async {
        await tester.tap(button);
        await tester.pump();
        await tester.pump();
      }

      await tester.pumpWidget(const FamilyGamesApp());
      await tester.ensureVisible(find.text('Devinettes'));
      await tester.pumpAndSettle();
      await tap(find.text('Devinettes'));
      // The page slides in.
      await tester.pump(const Duration(seconds: 1));
      expect(said.single, startsWith('Devinette, thème : '));
      expect(find.text('Indice 1 sur 3 : 3 points'), findsOneWidget);
      await tap(find.text('Pause'));
      await tap(find.text('Reprendre'));
      await tap(find.text('Indice suivant'));
      expect(find.text('Indice 2 sur 3 : 2 points'), findsOneWidget);
      await tap(find.text('BUZZ').last);
      expect(find.text('Rien entendu'), findsOneWidget);
      await tap(find.text('Voir la réponse'));
      await tap(find.text('Bonne réponse'));
      expect(said.last, startsWith('Bravo, équipe rouge'));
      expect(find.text('2'), findsOneWidget);
      await tap(find.text('Devinette suivante'));
      await tap(find.text('Pause'));
    });
  }

  for (final (name, players) in [('', 4), ('Léa', 5)]) {
    testWidgets('the next game has $players players after « $name »', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      listenTv(tester);
      await open(tester, "L'imposteur");
      expect(find.byType(TextField), findsNWidgets(4));
      await tester.enterText(find.byType(TextField).first, name);
      await tester.pump();
      expect(
        find.byTooltip('Retirer ce joueur'),
        name.isEmpty ? findsNothing : findsOneWidget,
      );
      await press(tester, '+');
      await press(tester, 'Distribuer les cartes');

      await tester.pumpWidget(const SizedBox());
      await open(tester, "L'imposteur");
      expect(find.byType(TextField), findsNWidgets(players));
    });
  }

  testWidgets('the players page works with the keyboard open', (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester, "L'imposteur");
    tester.view.viewInsets = const FakeViewPadding(bottom: 230);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Distribuer les cartes'));
    await tester.pumpAndSettle();
    expect(find.byType(DealPage), findsOneWidget);
  });
}
