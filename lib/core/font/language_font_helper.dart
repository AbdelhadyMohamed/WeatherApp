import 'package:flutter/material.dart';

import '../../utilities/enum.dart';

/// Helper class to get appropriate font family based on app language
class LanguageFontHelper {
  /// Get font family name based on current language
  /// - English: Poppins
  /// - Arabic: Poppins (supports Arabic)
  /// - Chinese: Noto Sans SC (from Google Fonts)
  static String getFontFamily(Languages language) {
    switch (language) {

      case Languages.en:
        return "Poppins";
      case Languages.ar:
        return "Poppins";
    }
  }

  /// Get TextTheme based on current language
  static TextTheme getTextTheme(Languages language, TextTheme baseTheme) {
    switch (language) {
      case Languages.en:
      case Languages.ar:
        return baseTheme.apply(fontFamily: 'Poppins');
    }
  }
}
