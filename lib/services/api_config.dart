class ApiConfig {
  static const host = String.fromEnvironment('API_HOST', defaultValue: 'http://localhost:4000');
  static const baseUrl = '$host/api';
}
