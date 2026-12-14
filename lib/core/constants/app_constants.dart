abstract class AppConstants {
  static const String appName = 'SK Tech Technician';
  static const String appLogo = 'assets/images/sklogo1.jpeg';
  static const String secureStoragePrefix = 'sk_tech_';
  static const String tokenKey = '${secureStoragePrefix}jwt_token';
  static const String refreshTokenKey = '${secureStoragePrefix}refresh_token';
  static const String userSessionKey = '${secureStoragePrefix}user_session';
  static const String userNameKey = '${secureStoragePrefix}user_name';
  static const String userIdKey = '${secureStoragePrefix}user_id';
  static const String userEmailKey = '${secureStoragePrefix}user_email';
  static const String userPhoneKey = '${secureStoragePrefix}user_phone';
}
