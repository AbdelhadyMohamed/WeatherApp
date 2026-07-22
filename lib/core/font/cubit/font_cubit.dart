import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../../utilities/enum.dart';
import '../../../utilities/shared_preferences.dart';

part 'font_state.dart';

class FontCubit extends Cubit<FontState> {
  static const double _defaultFontScaleSize = 1;
  static const FontFamilyTypes _defaultFontFamily = FontFamilyTypes.alexandria;

  FontCubit()
      : super(
          const FontState(
            fontSizeScale: _defaultFontScaleSize,
            fontFamily: _defaultFontFamily,
          ),
        ) {
    fetchFontSettings();
  }

  void fetchFontSettings() {
    emit(
      state.copyWith(
        fontSizeScale:
            SharedPref.getFontSizeScale() ?? _defaultFontScaleSize,
        fontFamily: SharedPref.getFontFamily() ?? _defaultFontFamily,
      ),
    );
  }

  Future<void> changeFontFamily({required FontFamilyTypes fontFamily}) async {
    if (state.fontFamily == fontFamily) return;
    await SharedPref.setFontFamily(fontFamily: fontFamily);
    emit(state.copyWith(fontFamily: fontFamily));
  }
}
