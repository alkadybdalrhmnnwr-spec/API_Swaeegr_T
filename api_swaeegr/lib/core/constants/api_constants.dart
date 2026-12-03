class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://week5api-alkady.somee.com';

  static const String loginEndpoint = '/api/Auth/login';
  static const String registerEndpoint = '/api/Auth/register';
  static const String refreshTokenEndpoint = '/api/Auth/refresh-token';
  static const String categoriesEndpoint = '/api/Categories';

  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userEmailKey = 'user_email';
}