import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiErrorHandler {
  static ApiException handle(dynamic error) {
    if (error is ApiException) return error;

    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      final data = error.response?.data;

      if (data is Map<String, dynamic>) {
        if (data['errors'] is Map<String, dynamic>) {
          final errorsMap = data['errors'] as Map<String, dynamic>;
          final messages = <String>[];
          for (final entry in errorsMap.entries) {
            if (entry.value is List) {
              messages.addAll((entry.value as List).map((e) => e.toString()));
            } else if (entry.value != null) {
              messages.add(entry.value.toString());
            }
          }
          if (messages.isNotEmpty) {
            return ApiException(messages.join(' • '), statusCode: statusCode);
          }
        }

        final detail = data['detail'] ?? data['title'] ?? data['message'];
        if (detail != null && detail.toString().trim().isNotEmpty) {
          return ApiException(detail.toString(), statusCode: statusCode);
        }
      } else if (data is String && data.trim().isNotEmpty) {
        return ApiException(data, statusCode: statusCode);
      }

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ApiException(
            'انتهت مهلة الاتصال بالخادم، حاول مرة أخرى.',
            statusCode: statusCode,
          );
        case DioExceptionType.connectionError:
          return ApiException(
            'تعذر الاتصال بالإنترنت أو بالخادم.',
            statusCode: statusCode,
          );
        case DioExceptionType.badResponse:
          if (statusCode == 401) {
            return ApiException(
              'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مجدداً.',
              statusCode: 401,
            );
          }
          if (statusCode == 403) {
            return ApiException(
              'ليس لديك صلاحية لتنفيذ هذا الإجراء.',
              statusCode: 403,
            );
          }
          if (statusCode == 404) {
            return ApiException(
              'العنصر أو المسار المطلوب غير موجود.',
              statusCode: 404,
            );
          }
          return ApiException(
            'حدث خطأ من الخادم (رمز الحالة: ${statusCode ?? 'غير معروف'}).',
            statusCode: statusCode,
          );
        case DioExceptionType.cancel:
          return ApiException('تم إلغاء الطلب.');
        default:
          return ApiException('حدث خطأ غير متوقع أثناء الاتصال بالشبكة.');
      }
    }

    return ApiException(error.toString());
  }
}