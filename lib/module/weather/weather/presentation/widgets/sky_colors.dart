import 'package:flutter/material.dart';

import '../../data_layer/models/weather_model.dart';

/// The background gradient IS the weather: pick sky colors from the
/// fetched condition so the whole screen reflects the result.
class SkyColors {
  // clear day
  static const List<Color> day = [Color(0xFF3F8FD6), Color(0xFFA9D6F5)];
  // clear night
  static const List<Color> night = [Color(0xFF182A4D), Color(0xFF3D5B8C)];
  // cloudy / mist / fog
  static const List<Color> cloudy = [Color(0xFF5E7A99), Color(0xFFAEBFCF)];
  // rain / drizzle / storm / snow
  static const List<Color> rain = [Color(0xFF46586E), Color(0xFF8FA3B5)];
  // idle / loading / error -> calm neutral sky
  static const List<Color> idle = [Color(0xFF4E86BC), Color(0xFF9CC4E4)];

  static List<Color> forWeather(WeatherModel? weather) {
    if (weather == null) return idle;

    final c = weather.condition.toLowerCase();
    if (c.contains('rain') ||
        c.contains('drizzle') ||
        c.contains('storm') ||
        c.contains('thunder') ||
        c.contains('snow') ||
        c.contains('sleet')) {
      return rain;
    }
    if (c.contains('cloud') ||
        c.contains('overcast') ||
        c.contains('mist') ||
        c.contains('fog')) {
      return cloudy;
    }
    return weather.isDay ? day : night;
  }
}
