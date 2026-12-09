import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  /// Righteous wordmark used for the app name.
  static TextStyle logo({double size = 24, Color color = AppColors.ink}) =>
      GoogleFonts.righteous(
        fontSize: size,
        color: color,
        fontWeight: FontWeight.w400,
      );

  /// Archivo for headings and DM Sans for body copy and supporting text.
  static TextTheme get textTheme {
    final body = GoogleFonts.dmSansTextTheme().apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    );
    final headings = GoogleFonts.archivoTextTheme(body);
    return body.copyWith(
      displayLarge: headings.displayLarge,
      displayMedium: headings.displayMedium,
      displaySmall: headings.displaySmall,
      headlineLarge: headings.headlineLarge,
      headlineMedium: headings.headlineMedium,
      headlineSmall: headings.headlineSmall,
      titleLarge: headings.titleLarge,
      titleMedium: headings.titleMedium,
      titleSmall: headings.titleSmall,
    );
  }

  static TextStyle get screenTitle => GoogleFonts.archivo(
    fontSize: 21,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
  static TextStyle get sectionLabel => GoogleFonts.archivo(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
    color: AppColors.mute,
  );
  static TextStyle get caption =>
      GoogleFonts.dmSans(fontSize: 12.5, color: AppColors.mute);
  static TextStyle get button =>
      GoogleFonts.dmSans(fontSize: 14, fontWeight: FontWeight.w600);
  static TextStyle get statNumber => GoogleFonts.archivo(
    fontSize: 26,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static TextStyle tabLabel({Color color = AppColors.ink}) =>
      GoogleFonts.archivo(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: color,
      );
}
