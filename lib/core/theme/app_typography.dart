import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  AppTypography._();

  static ThemeData apply(ThemeData theme) {
    return theme.copyWith(
      textTheme: GoogleFonts.interTextTheme(theme.textTheme),
      primaryTextTheme: GoogleFonts.interTextTheme(theme.primaryTextTheme),
    );
  }
}
