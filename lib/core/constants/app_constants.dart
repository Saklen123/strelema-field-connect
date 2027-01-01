class AppConstants {
  AppConstants._();

  // Application information
  static const String appName = 'Strelema Field Connect';
  static const String appVersion = '1.0.0';

  // Database configuration
  static const String databaseName = 'strelema.db';
  static const int databaseVersion = 1;

  // Mock JSON assets
  static const String clientsAsset = 'assets/mock/clients.json';
  static const String dashboardAsset = 'assets/mock/dashboard.json';
  static const String wardsAsset = 'assets/mock/wards.json';
  static const String categoriesAsset = 'assets/mock/categories.json';

  // Sync statuses
  static const String pendingSync = 'pending';
  static const String synced = 'synced';

  // Network configuration
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // Mock API response delay
  static const Duration mockResponseDelay = Duration(seconds: 1);
}
