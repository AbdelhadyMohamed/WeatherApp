part of 'language_cubit.dart';

@immutable
class LanguageState {
  final Languages appLang;

  const LanguageState({required this.appLang});

  LanguageState copyWith({Languages? appLang}) {
    return LanguageState(appLang: appLang ?? this.appLang);
  }
}
