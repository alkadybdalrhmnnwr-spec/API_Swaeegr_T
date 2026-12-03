import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response;
import '../../routes/app_routes.dart';
import '../constants/api_constants.dart';
import '../storage/token_storage_service.dart';

class AuthInterceptor extends Interceptor {
  final TokenStorageService _storage;
  final Dio _dio;
  bool _isRefreshing = false;

  AuthInterceptor(this._storage, this._dio);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final isAuthRequest = options.path.contains(ApiConstants.loginEndpoint) ||
        options.path.contains(ApiConstants.registerEndpoint);

    if (!isAuthRequest) {
      final token = _storage.accessToken;
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final isAuthPath = err.requestOptions.path.contains(ApiConstants.loginEndpoint) ||
        err.requestOptions.path.contains(ApiConstants.registerEndpoint) ||
        err.requestOptions.path.contains(ApiConstants.refreshTokenEndpoint);

    if (err.response?.statusCode == 401 && !isAuthPath) {
      final refreshToken = _storage.refreshToken;
      if (refreshToken != null && refreshToken.isNotEmpty && !_isRefreshing) {
        _isRefreshing = true;
        try {
          final refreshDio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
          final response = await refreshDio.post(
            ApiConstants.refreshTokenEndpoint,
            data: {'refreshToken': refreshToken},
          );

          final newAccessToken =
              response.data['accessToken'] ?? response.data['token'];
          if (newAccessToken != null) {
            await _storage.updateAccessToken(newAccessToken.toString());
            if (response.data['refreshToken'] != null) {
              await _storage.saveSession(
                accessToken: newAccessToken.toString(),
                refreshToken: response.data['refreshToken'].toString(),
                userEmail: _storage.userEmail,
              );
            }

            final retryOptions = err.requestOptions;
            retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';
            final retriedResponse = await _dio.fetch(retryOptions);
            _isRefreshing = false;
            return handler.resolve(retriedResponse);
          }
        } catch (_) {
        } finally {
          _isRefreshing = false;
        }
      }

      await _storage.clearSession();
      if (Get.currentRoute != AppRoutes.login) {
        Get.offAllNamed(AppRoutes.login);
      }
    }

    handler.next(err);
  }
}