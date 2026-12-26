abstract final class AppConfig {
  // Configuration is public application data. Never put secrets here.
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
}
