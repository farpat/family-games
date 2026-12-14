import 'dart:math';

import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const background = Color(0xFF14161F);
  static const surface = Color(0xFF1F2231);
  static const border = Color(0xFF3A3E52);
  static const text = Color(0xFFF5F3EE);
  static const muted = Color(0xFFB9BCCB);
  static const faint = Color(0xFF8F93A8);
  static const ink = Color(0xFF14161F);
  static const peach = Color(0xFFF2C4A8);
  static const onPeach = Color(0xFF2B1A14);
}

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
