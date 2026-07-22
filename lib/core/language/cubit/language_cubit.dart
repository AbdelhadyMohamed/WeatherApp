import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../../utilities/enum.dart';
import '../../../utilities/shared_preferences.dart';
part 'language_state.dart';

class LanguageCubit extends Cubit<LanguageState> {
  LanguageCubit() : super(LanguageState(appLang: _defaultLanguage)) {
    fetchLocale();
  }

  static Languages get _defaultLanguage {
    return switch (SharedPref.getLanguage()) {
      'ar' => Languages.ar,
      _ => Languages.en,
    };
  }

  Future<void> fetchLocale() async {
    final savedLanguage = SharedPref.getLanguage();

    if (savedLanguage == null) {
      Languages language;
      if (!kDebugMode) {
        final systemLocales = WidgetsBinding
            .instance.platformDispatcher.locales
            .map((locale) => locale.languageCode)
            .toList();
        language = Languages.values.firstWhere(
          (lang) => systemLocales.contains(lang.name),
          orElse: () => _defaultLanguage,
        );
      } else {
        language = _defaultLanguage;
      }
      emit(state.copyWith(appLang: language));
      return;
    }

    emit(
      state.copyWith(
        appLang: Languages.values.firstWhere(
          (lang) => lang.name == savedLanguage,
          orElse: () => _defaultLanguage,
        ),
      ),
    );
  }

  Future<void> changeLanguage({Languages? language}) async {
    final Languages newLanguage = switch (language) {
      Languages.en => Languages.en,
      Languages.ar => Languages.ar,
      null => state.appLang == Languages.ar ? Languages.en : Languages.ar,
    };

    if (newLanguage == state.appLang) return;

    await SharedPref.setLanguage(lang: newLanguage.name);
    emit(state.copyWith(appLang: newLanguage));
  }
}
