part of 'weather_cubit.dart';

@immutable
sealed class WeatherState {}

// nothing searched yet
final class WeatherInitial extends WeatherState {}

// request in flight
final class WeatherLoading extends WeatherState {}

final class WeatherLoaded extends WeatherState {
  final WeatherModel weather;

  // true when the data came from the local cache (offline mode)
  final bool fromCache;

  WeatherLoaded(this.weather, {this.fromCache = false});
}

final class WeatherError extends WeatherState {
  // either one of our i18n keys (no_internet / empty_city / request_failed)
  // or the raw message from the API ("No matching location found.")
  final String message;

  WeatherError(this.message);
}
