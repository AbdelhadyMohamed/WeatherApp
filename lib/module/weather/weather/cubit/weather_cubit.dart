import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';
import 'package:template/utilities/shared_preferences.dart';

import '../data_layer/models/weather_model.dart';
import '../data_layer/web_services/weather_data_handler.dart';

part 'weather_state.dart';

class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit() : super(WeatherInitial());

  // called once when the screen opens -> show last result even if offline
  void loadCachedWeather() {
    final cached = SharedPref.getLastWeather();
    if (cached != null) emit(WeatherLoaded(cached, fromCache: true));
  }

  Future<void> getWeather(String city) async {
    final query = city.trim();

    // don't bother the API with an empty search
    if (query.isEmpty) {
      emit(WeatherError('empty_city'));
      return;
    }

    emit(WeatherLoading());

    final result = await WeatherDataHandler.getCurrentWeather(query);
    result.fold(
      (failure) => emit(WeatherError(failure.errorModel.statusMessage)),
      (weather) {
        // cache it so we have something to show next time we're offline
        SharedPref.saveLastWeather(weather: weather);
        emit(WeatherLoaded(weather));
      },
    );
  }
}
