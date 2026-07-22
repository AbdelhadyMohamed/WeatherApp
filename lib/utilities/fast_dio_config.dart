import 'package:fast_dio/fast_dio.dart';
import 'package:template/utilities/shared_preferences.dart';


class FastDioConfig {
  static void init() {
    FastDio.initialize(
      genericDataKey: "data",
      checkStatusKey: "status",
      getErrorMessageFromResponse: (dynamic response) {
        if (response["message"] != null) {
          return response["message"].toString();
        }
        if (response["data"] != null && response["data"]["message"] != null) {
          return response["data"]["message"].toString();
        }
        if (response["data"] != null && response["data"]["error"] != null) {
          return response["data"]["error"].toString();
        }
        return "An error occurred";
      },
      onGetResponseStatusCode: (int statusCode) {
        switch (statusCode) {
          case 200:
          case 201:
          case 204:
          case 302:
          case 403:
            break;
          case 400:
            break;
          case 401:
            break;
          case 406:
            break;
          case 503:
            break;
        }
      },
      checkResponseIsSuccess: (p1) => true,

      // اختياري — مزايا fast_dio الزيادة:
      // connectTimeout: const Duration(seconds: 30),
      // receiveTimeout: const Duration(seconds: 60),
      // enableLogging: true, // افتراضيًا kDebugMode
    );

    FastDioHeader().addHeader("Accept", "*/*");
    FastDioHeader().addHeader("content-type", "application/json");
    FastDioHeader().addHeader("X-Lang", SharedPref.getLanguage()??'en');
    FastDioHeader().addDynamicHeader(
      "Authorization",
          () async => "Bearer token",
    );
  }
}