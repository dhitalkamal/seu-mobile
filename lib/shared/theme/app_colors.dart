import 'package:flutter/material.dart';

/// Sansaar brand colours — mirrors the C2 design-system palette.
class AppColors {
  // brand
  static const navy = Color(0xFF121D3F);
  static const deep = Color(0xFF050A26);
  static const coral = Color(0xFFE83151);
  static const gold = Color(0xFFDBA13D);

  // alias kept for existing usages
  static const primary = navy;
  static const secondary = coral;
  static const tertiary = gold;
  static const error = coral;

  // surfaces
  static const background = Color(0xFFFAF9F6); // paper
  static const surface = Color(0xFFFFFFFF);
  static const low = Color(0xFFEEF0F3);
  static const mid = Color(0xFFE7E9ED);
  static const high = Color(0xFFDFE2E7);
  static const border = Color(0xFF45464E); // used with opacity
  static const borderColor = Color(0xFFE7E9ED);

  // text
  static const textPrimary = Color(0xFF19191E);
  static const textSecondary = Color(0xFF45464E);
  static const textMuted = Color(0xFF6B6C75);
  static const textHint = Color(0xFF9B9CA4);

  // soft tints (for chip backgrounds)
  static const lavender = Color(0xFFDCE1FF);
  static const mint = Color(0xFFD8EFE2);
  static const peach = Color(0xFFFFDDAE);
  static const softCoral = Color(0xFFFFDADA);

  // semantic
  static const success = Color(0xFF16A34A);
  static const warn = Color(0xFF8A5A00);

  static const white = Colors.white;
}
