class AppEnv {
  const AppEnv._();

  static String get apiBaseUrl => const String.fromEnvironment('API_BASE_URL');
}
