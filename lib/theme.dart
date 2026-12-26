import 'dart:math';

import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  /// The text on the cloth, and the paper of the cards and the tiles.
  static const text = Color(0xFFF5F3EE);
  static const paper = text;
  static const muted = Color(0xFFDEDFD6);
  static const faint = Color(0xFFC3CAC2);

  /// The text on the paper.
  static const ink = Color(0xFF14161F);
  static const inkMuted = Color(0xFF55586A);

  /// On the paper: the last seconds, the forbidden words, the hanged man.
  static const alert = Color(0xFFA3262E);

  /// The second choice buttons.
  static const wood = Color(0xFF633C22);
  static const woodEdge = Color(0xFFD0A67A);

  /// The side of a letter tile.
  static const tileEdge = Color(0xFFB5AFA3);

  /// The cloth of the card table, under every screen.
  static const felt = Color(0xFF24564A);
  static const feltShade = Color(0xFF16342C);
  static const peach = Color(0xFFF2C4A8);
}

/// The smallest comfortable touch target, even on a phone.
const touchTarget = 48.0;

/// Text in the app font. The font is variable, so the weight goes
/// through a font variation.
TextStyle appText(
  double size, {
  double weight = 700,
  Color color = AppColors.text,
  double? height,
  double? letterSpacing,
}) {
  return TextStyle(
    fontFamily: 'BricolageGrotesque',
    fontSize: size,
    fontVariations: [FontVariation.weight(weight)],
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );
}

/// Screens are drawn for a 1280 px wide landscape tablet.
/// This factor scales every size to the real screen, phone included.
double scaleOf(BuildContext context, {double designHeight = 800}) {
  final size = MediaQuery.sizeOf(context);
  return min(size.width / 1280, size.height / designHeight);
}
