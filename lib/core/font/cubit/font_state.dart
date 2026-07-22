part of 'font_cubit.dart';

@immutable
class FontState {
  final double fontSizeScale;
  final FontFamilyTypes fontFamily;

  const FontState({
    required this.fontSizeScale,
    required this.fontFamily,
  });

  FontState copyWith({
    double? fontSizeScale,
    FontFamilyTypes? fontFamily,
  }) {
    return FontState(
      fontSizeScale: fontSizeScale ?? this.fontSizeScale,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }
}
