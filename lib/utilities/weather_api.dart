/// weatherapi.com constants.
/// Separate from [APIEndPoint] because it's a different host and it uses
/// a `key` query param instead of a Bearer token.
class WeatherAPI {
  static const String baseUrl = 'https://api.weatherapi.com/v1/';

  // TODO: move the key to --dart-define / env config for production
  static const String apiKey = '6f27a7b9512c4882a45162444252101';

  // usage: current.json?key=<apiKey>&q=<city>
  static const String currentWeather = '${baseUrl}current.json';

  // autocomplete endpoint, feeds the suggestions dropdown
  static const String searchCity = '${baseUrl}search.json';
}
