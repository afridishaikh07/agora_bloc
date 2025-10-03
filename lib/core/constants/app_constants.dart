class AppConstants {
  // API Endpoints
  static const String baseUrl = 'https://reqres.in/api';
  static const String loginEndpoint = '$baseUrl/login';
  static const String usersEndpoint = '$baseUrl/users';
  static const String reqResApiKey = 'reqres-free-v1';

  // Agora Configuration
  static const String agoraAppId = 'YOUR_AGORA_APP_ID';
  static const String defaultChannelName = 'test_channel';
  static const bool useTestMode = true;

  // SharedPreferences Keys
  static const String tokenKey = 'auth_token';
  static const String usersCacheKey = 'users_cache';
  static const String lastRefreshKey = 'last_refresh';

  // App Configuration
  static const String appName = 'Agora Video Call';
  static const String appVersion = '1.0.0';
}
