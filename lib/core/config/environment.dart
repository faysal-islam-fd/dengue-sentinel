/// Environment configuration for the app
class Environment {
  // API Configuration
  static const String apiBaseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: _defaultApiUrl,
  );
  
  static const bool useMockData = bool.fromEnvironment(
    'USE_MOCK_DATA',
    defaultValue: _defaultUseMockData,
  );
  
  // Default values for different environments
  static const String _defaultApiUrl = 'http://localhost:8000';
  static const bool _defaultUseMockData = false; // Now using real ML backend!
  
  // Environment detection
  static bool get isProduction => apiBaseUrl.contains('api.denguesentinel.bd');
  static bool get isDevelopment => !isProduction;
  
  // API Endpoints
  static String get predictOutbreakUrl => '$apiBaseUrl/api/v1/predict/outbreak';
  static String get predictEnsembleUrl => '$apiBaseUrl/api/v1/predict/ensemble';
  static String get predictPeriodUrl => '$apiBaseUrl/api/v1/predict/period';
  static String get modelMetricsUrl => '$apiBaseUrl/api/v1/models';
  static String get districtsUrl => '$apiBaseUrl/api/v1/districts';
  static String get larvaReportsUrl => '$apiBaseUrl/api/v1/larva-reports';
  static String get healthCheckUrl => '$apiBaseUrl/health';
  
  // Timeout durations
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration connectionTimeout = Duration(seconds: 10);
  
  // Feature flags
  static const bool enableLarvaReporting = true;
  static const bool enablePushNotifications = false; // Future feature
  static const bool enableOfflineMode = true;
  
  // Logging
  static bool get enableApiLogging => isDevelopment;
  static bool get enableErrorReporting => isProduction;
  
  // Print configuration for debugging
  static void printConfig() {
    print('=== DENGUE SENTINEL CONFIGURATION ===');
    print('Environment: ${isProduction ? "PRODUCTION" : "DEVELOPMENT"}');
    print('API Base URL: $apiBaseUrl');
    print('Use Mock Data: $useMockData');
    print('Larva Reporting: ${enableLarvaReporting ? "ENABLED" : "DISABLED"}');
    print('API Timeout: ${apiTimeout.inSeconds}s');
    print('=====================================');
  }
}



