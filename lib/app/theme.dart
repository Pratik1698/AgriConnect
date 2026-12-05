import 'package:flutter/material.dart';

/// Initial brand colour (agricultural green). Final branding comes later.
const Color brandSeedColor = Color(0xFF2E7D32);

/// The app's Material 3 theme.
///
/// Uses the phone's own fonts (including its Devanagari font) and keeps
/// Material's default 48 dp minimum touch targets.
ThemeData buildAppTheme() {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: brandSeedColor),
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}
