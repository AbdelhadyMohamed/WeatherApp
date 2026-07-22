import 'package:equatable/equatable.dart';

/// What we actually need from the current.json response
/// ({location: {...}, current: {...}}), flattened into one model.
class WeatherModel extends Equatable {
  final String cityName;
  final String country;
  final double tempC;
  final String condition; // "Sunny", "Partly cloudy", ...
  final String iconUrl;
  final bool isDay; // drives the day / night background gradient
  final int humidity;
  final double windKph;
  final String lastUpdated;

  const WeatherModel({
    required this.cityName,
    required this.country,
    required this.tempC,
    required this.condition,
    required this.iconUrl,
    required this.isDay,
    required this.humidity,
    required this.windKph,
    required this.lastUpdated,
  });

  // parsing from the API response
  factory WeatherModel.fromMap(Map<String, dynamic> json) {
    final location = json['location'] ?? {};
    final current = json['current'] ?? {};
    final condition = current['condition'] ?? {};

    // icon comes protocol-relative ("//cdn.weatherapi.com/...") so fix it here
    final String rawIcon = condition['icon']?.toString() ?? '';

    return WeatherModel(
      cityName: location['name']?.toString() ?? '',
      country: location['country']?.toString() ?? '',
      tempC: (current['temp_c'] as num?)?.toDouble() ?? 0,
      condition: condition['text']?.toString() ?? '',
      iconUrl: rawIcon.startsWith('//') ? 'https:$rawIcon' : rawIcon,
      isDay: current['is_day'] == 1,
      humidity: (current['humidity'] as num?)?.toInt() ?? 0,
      windKph: (current['wind_kph'] as num?)?.toDouble() ?? 0,
      lastUpdated: current['last_updated']?.toString() ?? '',
    );
  }

  // toJson/fromJson are only used for the shared_preferences cache
  Map<String, dynamic> toJson() => {
        'cityName': cityName,
        'country': country,
        'tempC': tempC,
        'condition': condition,
        'iconUrl': iconUrl,
        'isDay': isDay,
        'humidity': humidity,
        'windKph': windKph,
        'lastUpdated': lastUpdated,
      };

  factory WeatherModel.fromJson(Map<String, dynamic> json) => WeatherModel(
        cityName: json['cityName'] ?? '',
        country: json['country'] ?? '',
        tempC: (json['tempC'] as num?)?.toDouble() ?? 0,
        condition: json['condition'] ?? '',
        iconUrl: json['iconUrl'] ?? '',
        isDay: json['isDay'] ?? true,
        humidity: (json['humidity'] as num?)?.toInt() ?? 0,
        windKph: (json['windKph'] as num?)?.toDouble() ?? 0,
        lastUpdated: json['lastUpdated'] ?? '',
      );

  @override
  List<Object?> get props =>
      [cityName, country, tempC, condition, iconUrl, isDay, humidity, windKph, lastUpdated];
}
