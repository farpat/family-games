import 'package:material_ui/material_ui.dart';

/// One team per side of the tablet.
enum Team {
  blue(
    name: 'Équipe bleue',
    shortName: 'Bleue',
    buzzedText: "L'équipe bleue a buzzé",
    band: Color(0xFF234A86),
    buzzer: Color(0xFF9DB8E6),
    buzzerShadow: Color(0xFF6F8DBF),
    onBuzzer: Color(0xFF14213A),
  ),
  red(
    name: 'Équipe rouge',
    shortName: 'Rouge',
    buzzedText: "L'équipe rouge a buzzé",
    band: Color(0xFF8E2A35),
    buzzer: Color(0xFFE89A9F),
    buzzerShadow: Color(0xFFBF6F76),
    onBuzzer: Color(0xFF3A1418),
  );

  const Team({
    required this.name,
    required this.shortName,
    required this.buzzedText,
    required this.band,
    required this.buzzer,
    required this.buzzerShadow,
    required this.onBuzzer,
  });

  Team get other => this == blue ? red : blue;

  final String name;
  final String shortName;
  final String buzzedText;
  final Color band;
  final Color buzzer;
  final Color buzzerShadow;
  final Color onBuzzer;
}
