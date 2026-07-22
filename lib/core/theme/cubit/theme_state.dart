part of 'theme_cubit.dart';

@immutable
class ThemeState {
  final ThemeModel appTheme;

  const ThemeState({required this.appTheme});

  ThemeState copyWith({ThemeModel? appTheme}) {
    return ThemeState(appTheme: appTheme ?? this.appTheme);
  }
}
