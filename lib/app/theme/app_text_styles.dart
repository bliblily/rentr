import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

abstract final class AppTextStyles {
  /// Righteous wordmark used for the app name.
  static TextStyle logo({double size = 24, Color color = AppColors.ink}) =>
      GoogleFonts.righteous(fontSize: size, color: color, fontWeight: FontWeight.w400);

  /// Poppins body theme.
  static TextTheme get textTheme =>
      GoogleFonts.poppinsTextTheme().apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);

  static TextStyle get screenTitle =>
      GoogleFonts.poppins(fontSize: 21, fontWeight: FontWeight.w600, color: AppColors.ink);
  static TextStyle get sectionLabel => GoogleFonts.poppins(
      fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: AppColors.mute);
  static TextStyle get caption =>
      GoogleFonts.poppins(fontSize: 12.5, color: AppColors.mute);
  static TextStyle get button =>
      GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600);
  static TextStyle get statNumber =>
      GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w600, color: AppColors.ink);
}
