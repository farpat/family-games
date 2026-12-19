import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'menu_screen.dart';
import 'sounds.dart';
import 'theme.dart';
import 'tv/tv_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  // Nobody touches the phone while a team mimes or draws.
  await WakelockPlus.enable();
  // The reels of the draw move in time with this sound.
  Sound.draw.prepare();
  runApp(const FamilyGamesApp());
}

/// Started by Android on the second screen (the TV), in its own engine.
@pragma('vm:entry-point')
void tvMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TvApp());
}

class FamilyGamesApp extends StatelessWidget {
  const FamilyGamesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jeux en famille',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.feltShade,
        fontFamily: 'BricolageGrotesque',
      ),
      home: const MenuScreen(),
    );
  }
}
