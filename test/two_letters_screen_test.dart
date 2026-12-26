import 'package:family_games/games/team.dart';
import 'package:family_games/games/two_letters/draw_timeline.dart';
import 'package:family_games/games/two_letters/two_letters_game.dart';
import 'package:family_games/games/two_letters/two_letters_screen.dart';
import 'package:family_games/widgets/buzzer_panel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The gong rings when the countdown reaches 1.
  for (final (heard, isTimeOver) in [
    (['xyz'], false),
    (null, true),
  ]) {
    testWidgets('the phone hears $heard: time over is $isTimeOver', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1600, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final game = TwoLettersGame(
        listen: () => Future.delayed(const Duration(seconds: 1), () => heard),
      );
      await tester.pumpWidget(MaterialApp(home: TwoLettersScreen(game: game)));
      await tester.pump(const Duration(milliseconds: drawMs + 100));

      game.buzz(Team.blue);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 3));

      final panel = tester
          .widgetList<BuzzerPanel>(find.byType(BuzzerPanel))
          .firstWhere((panel) => panel.team == Team.blue);
      expect(panel.countdown == 1, isTimeOver);
      await tester.pumpWidget(const SizedBox());
      game.dispose();
    });
  }

  for (final (fits, label) in [(true, 'Mot juste'), (false, 'Mot faux')]) {
    testWidgets('a screen reader says « $label »', (tester) async {
      tester.view.physicalSize = const Size(1600, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late final TwoLettersGame game;
      game = TwoLettersGame(
        listen: () async => [game.firstLetter + game.secondLetter],
        judgeTheme: (_, _) async => fits,
      );
      await tester.pumpWidget(MaterialApp(home: TwoLettersScreen(game: game)));
      await tester.pump(const Duration(milliseconds: drawMs + 100));

      game.buzz(Team.blue);
      await tester.pump();
      await tester.pump();

      expect(find.bySemanticsLabel(label), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      game.dispose();
    });
  }
}
