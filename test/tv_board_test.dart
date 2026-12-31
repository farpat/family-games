import 'package:family_games/games/drawing/drawing_screen.dart';
import 'package:family_games/games/mimes/mimes_screen.dart';
import 'package:family_games/games/one_word/one_word_screen.dart';
import 'package:family_games/games/team.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The boards sent to the TV, oldest first.
List<Map<Object?, Object?>> listenBoards(WidgetTester tester) {
  final boards = <Map<Object?, Object?>>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('family_games/secure'),
    (call) async => null,
  );
  messenger.setMockMethodCallHandler(const MethodChannel('family_games/tv'), (
    call,
  ) async {
    if (call.arguments case final Map<Object?, Object?> board) {
      boards.add(board);
    }
    return null;
  });
  return boards;
}

/// Opens [game] above a home page, to see the players leave it.
Future<void> openGame(WidgetTester tester, Widget game) async {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(home: Text('Home')));
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .push(MaterialPageRoute<void>(builder: (_) => game));
  await tester.pumpAndSettle();
}

Future<void> startTurn(WidgetTester tester) async {
  await tester.tap(find.text('Voir mon mot'));
  await tester.pumpAndSettle();
  await tester.tap(find.text("C'est parti"));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('the TV clock goes on while the word is held', (tester) async {
    final boards = listenBoards(tester);
    await openGame(tester, const DrawingScreen(turnSeconds: 60));
    await startTurn(tester);

    final finger = await tester.startGesture(
      tester.getCenter(find.text('Maintenir : mon mot')),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final firstSeconds = boards.last['secondsLeft']! as int;
    for (var second = 0; second < 3; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(boards.last['secondsLeft'], firstSeconds - 3);

    await finger.up();
    await tester.pump(const Duration(milliseconds: 100));
    final sent = boards.length;
    await tester.pump(const Duration(seconds: 2));
    expect(boards.length, sent, reason: 'the TV shows the drawing again');
  });

  testWidgets('leaving a turn asks first, even with no point', (tester) async {
    listenBoards(tester);
    await openGame(tester, const MimesScreen(turnSeconds: 60));
    await startTurn(tester);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Le tour sera perdu.'), findsOneWidget);
    await tester.tap(find.text('Quitter'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('the TV has the color of the team in Un mot', (tester) async {
    final boards = listenBoards(tester);
    await openGame(tester, const OneWordScreen());
    expect(boards.last['teamColor'], Team.blue.band.toARGB32());
  });
}
