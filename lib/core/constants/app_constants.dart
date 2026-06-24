class AppConstants {
  static const String androidBaseUrl = 'http://10.0.2.2:3000/api';
  static const String iosBaseUrl = 'http://localhost:3000/api';
  static const String defaultBaseUrl = 'http://localhost:3000/api';
  static const String authMeEndpoint = '/auth/me';
  static const String profileEndpoint = '/profile';
  static const Duration requestTimeout = Duration(seconds: 10);
}
