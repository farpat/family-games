import 'dart:io';

import 'package:family_games/main.dart';
import 'package:family_games/widgets/deal_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> openOnPhone(WidgetTester tester, String title) async {
  tester.view.physicalSize = const Size(2373, 1080);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  for (final channel in ['secure', 'tv']) {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      MethodChannel('family_games/$channel'),
      (call) async => null,
    );
  }
  await tester.pumpWidget(const FamilyGamesApp());
  await press(tester, title);
}

Future<void> press(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  // The test font is much wider than ours: nothing would fit.
  setUpAll(() async {
    final font = File('assets/fonts/BricolageGrotesque.ttf').readAsBytes();
    await (FontLoader(
      'BricolageGrotesque',
    )..addFont(font.then(ByteData.sublistView))).load();
  });

  testWidgets('a screen reader can press a letter of the hangman', (
    tester,
  ) async {
    await openOnPhone(tester, 'Pendu');
    tester.semantics.tap(find.semantics.byLabel('W'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('W')).value,
      anyOf('dans le mot', 'pas dans le mot'),
    );
  });

  testWidgets('a screen reader shows the secret card, then hides it', (
    tester,
  ) async {
    await openOnPhone(tester, "L'imposteur");
    await press(tester, 'Distribuer les cartes');
    final card = find.semantics.byLabel(RegExp('^Garder le doigt appuyé'));

    tester.semantics.tap(card);
    await tester.pumpAndSettle();
    expect(find.byType(RoleCard), findsOneWidget);

    tester.semantics.tap(card);
    await tester.pumpAndSettle();
    expect(find.byType(RoleCard), findsNothing);
    expect(find.text('Passer à Joueur 2'), findsOneWidget);
  });

  testWidgets('a screen reader sees the word to draw again', (tester) async {
    await openOnPhone(tester, 'Dessin à deviner');
    await press(tester, 'Démarrer le jeu');
    await press(tester, 'Voir mon mot');
    await tester.tap(find.text("C'est parti"));
    await tester.pump(const Duration(seconds: 1));

    final button = find.semantics.byLabel(RegExp('^Revoir mon mot'));
    tester.semantics.tap(button);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Mot affiché'), findsOneWidget);

    tester.semantics.tap(button);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Mot affiché'), findsNothing);
  });

  testWidgets('the secret cards fit with the biggest text of the phone', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await openOnPhone(tester, "L'imposteur");
    await press(tester, 'Distribuer les cartes');
    // An overflow fails the test by itself.
    final finger = await tester.startGesture(
      tester.getCenter(find.text('Garde le doigt appuyé')),
    );
    await tester.pump();
    await finger.up();
    await tester.pump();
    await press(tester, 'Passer à Joueur 2');
    expect(find.text('Joueur 2'), findsOneWidget);
  });
}
