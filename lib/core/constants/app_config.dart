enum Environment {
  dev,
  staging,
  prod,
}

abstract class AppConfig {
  static late Environment _environment;
  static late String _apiBaseUrl;
  static late int _connectTimeoutMs;
  static late int _receiveTimeoutMs;

  static void initialize({
    required Environment environment,
    required String apiBaseUrl,
    int connectTimeoutMs = 30000,
    int receiveTimeoutMs = 30000,
  }) {
    _environment = environment;
    _apiBaseUrl = apiBaseUrl;
    _connectTimeoutMs = connectTimeoutMs;
    _receiveTimeoutMs = receiveTimeoutMs;
  }

  static Environment get environment => _environment;
  static String get apiBaseUrl => _apiBaseUrl;
  static int get connectTimeoutMs => _connectTimeoutMs;
  static int get receiveTimeoutMs => _receiveTimeoutMs;

  static bool get isDev => _environment == Environment.dev;
  static bool get isProd => _environment == Environment.prod;
  static const String agoraAppId = '68dd1502394544a0952c18443d5112e4';
}
