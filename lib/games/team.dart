import 'package:material_ui/material_ui.dart';

/// One team per side of the tablet.
enum Team {
  blue(
    name: 'Équipe bleue',
    buzzedText: "L'équipe bleue a buzzé",
    band: Color(0xFF2C3D5E),
    buzzer: Color(0xFF9DB8E6),
    buzzerShadow: Color(0xFF6F8DBF),
    onBuzzer: Color(0xFF14213A),
  ),
  red(
    name: 'Équipe rouge',
    buzzedText: "L'équipe rouge a buzzé",
    band: Color(0xFF5E2C33),
    buzzer: Color(0xFFE89A9F),
    buzzerShadow: Color(0xFFBF6F76),
    onBuzzer: Color(0xFF3A1418),
  );

  const Team({
    required this.name,
    required this.buzzedText,
    required this.band,
    required this.buzzer,
    required this.buzzerShadow,
    required this.onBuzzer,
  });

  final String name;
  final String buzzedText;
  final Color band;
  final Color buzzer;
  final Color buzzerShadow;
  final Color onBuzzer;
}
