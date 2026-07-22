

class APIEndPoint {
  static  bool setProduction=false;
  static final ServerModel _dotNetApiServer = ServerModel(
      serverIsSecured: true,
      setProduction: setProduction,
      productionHost: "prod-api.brainiacs.mobi",
      testHost: "test-api.brainiacs.mobi",
      apiPrefix: "api/");
  static final ServerModel _signalRApiServer = ServerModel(
      serverIsSecured: true,
      setProduction: setProduction,
      productionHost: "prod-api.brainiacs.mobi",
      testHost: "test-api.brainiacs.mobi");

  static String get _baseURL => _dotNetApiServer.baseUrl;

  static String get baseUrl => _baseURL;

  //=========================== api User ====================================

  //===================== pagination with queryParameters ============================
  static Uri uri(
      {required String path, Map<String, dynamic> queryParameters = const {}}) {
    return Uri.parse(path).replace(queryParameters: {
      ...queryParameters,
      ...Uri.parse(path).queryParameters
    });
  }
}

class ServerModel{
  final bool serverIsSecured;
  final bool setProduction;
  final String? productionHost;
  final String? testHost;
  final int? port;
  final String? apiPrefix;

  ServerModel({required this.serverIsSecured, this.port,  this.productionHost, this.apiPrefix,this.testHost,this.setProduction=true});


  String get baseServer => "http${serverIsSecured ? "s" : ""}://${setProduction?productionHost:testHost}";
  String get baseUrl => Uri(
    scheme: "http${serverIsSecured ? "s" : ""}",
    host: setProduction?productionHost:testHost,
    port: port,
    path: apiPrefix??"",
  ).toString();
}