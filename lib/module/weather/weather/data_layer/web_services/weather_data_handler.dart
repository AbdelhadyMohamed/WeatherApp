import 'package:dio/dio.dart';
import 'package:fast_dio/fast_dio.dart'
    show Either, Left, Right, Failure, ServerFailure, RequestErrorModel;
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:template/core/network/network_info.dart';
import 'package:template/utilities/weather_api.dart';

import '../models/city_suggestion_model.dart';
import '../models/weather_model.dart';

/// Weather web service.
///
/// Note: we call Dio directly here instead of GenericRequest because
/// weatherapi.com returns a plain json object without the data/status
/// wrapper that FastDioConfig expects. We still return Either<Failure, T>
/// so the cubit handles errors the same way as the rest of the app.
class WeatherDataHandler {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  static Future<Either<Failure, WeatherModel>> getCurrentWeather(
    String city,
  ) async {
    // check connectivity first so the user gets a clear "no internet" message
    final NetworkInfo networkInfo =
        NetworkInfoImplementation(connectionChecker: InternetConnection());
    if (!await networkInfo.isConnected) {
      return Left(
        ServerFailure(RequestErrorModel.local(statusMessage: 'no_internet')),
      );
    }

    try {
      final response = await _dio.get(
        WeatherAPI.currentWeather,
        queryParameters: {'key': WeatherAPI.apiKey, 'q': city},
      );
      return Right(WeatherModel.fromMap(response.data));
    } on DioException catch (e) {
      // invalid city -> 400 with {"error": {"code": 1006, "message": "..."}}
      final data = e.response?.data;
      final String message = (data is Map && data['error'] is Map)
          ? data['error']['message'].toString()
          : 'request_failed';
      return Left(
        ServerFailure(RequestErrorModel.local(statusMessage: message)),
      );
    } catch (_) {
      // anything unexpected (bad json etc.)
      return Left(
        ServerFailure(RequestErrorModel.local(statusMessage: 'request_failed')),
      );
    }
  }

  /// City autocomplete for the dropdown. Failures just mean "no suggestions",
  /// so we swallow errors and return an empty list instead of a Failure.
  static Future<List<CitySuggestionModel>> searchCities(String query) async {
    try {
      final response = await _dio.get(
        WeatherAPI.searchCity,
        queryParameters: {'key': WeatherAPI.apiKey, 'q': query},
      );
      return (response.data as List)
          .map((e) => CitySuggestionModel.fromMap(e))
          .toList();
    } catch (_) {
      return const [];
    }
  }
}
