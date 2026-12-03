import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../models/auth_models.dart';

class AuthRepository {
  final Dio _dio;

  AuthRepository(this._dio);

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final cleanEmail = email.trim();
      final username = cleanEmail.contains('@')
          ? cleanEmail.split('@').first
          : cleanEmail;

      final response = await _dio.post(
        ApiConstants.loginEndpoint,
        data: {
          'username': username,
          'email': cleanEmail,
          'password': password,
        },
      );

      final map = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};

      final auth = AuthResponse.fromJson(map, fallbackEmail: cleanEmail);
      if (!auth.success || auth.accessToken.isEmpty) {
        final msg = auth.errors.isNotEmpty
            ? auth.errors.join(' • ')
            : (auth.message.isNotEmpty
                ? auth.message
                : 'فشل تسجيل الدخول أو لم يتم استلام التوكن.');
        throw ApiException(msg);
      }
      return auth;
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    try {
      final cleanEmail = email.trim();
      final username = cleanEmail.contains('@')
          ? cleanEmail.split('@').first
          : cleanEmail;

      final response = await _dio.post(
        ApiConstants.registerEndpoint,
        data: {
          'username': username,
          'email': cleanEmail,
          'password': password,
          'confirmPassword': password,
        },
      );

      if (response.data is Map<String, dynamic>) {
        final map = response.data as Map<String, dynamic>;
        final auth = AuthResponse.fromJson(map, fallbackEmail: cleanEmail);
        if (map.containsKey('success') && !auth.success) {
          final msg = auth.errors.isNotEmpty
              ? auth.errors.join(' • ')
              : (auth.message.isNotEmpty ? auth.message : 'فشل إنشاء الحساب.');
          throw ApiException(msg);
        }
      }
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }
}