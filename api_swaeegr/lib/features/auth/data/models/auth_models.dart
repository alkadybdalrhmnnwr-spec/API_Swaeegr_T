class AuthResponse {
  final bool success;
  final String message;
  final String accessToken;
  final String? refreshToken;
  final String? email;
  final List<String> errors;

  AuthResponse({
    required this.success,
    required this.message,
    required this.accessToken,
    this.refreshToken,
    this.email,
    this.errors = const [],
  });

  factory AuthResponse.fromJson(
    Map<String, dynamic> json, {
    String? fallbackEmail,
  }) {
    final token =
        (json['token'] ?? json['accessToken'] ?? json['jwt'] ?? '').toString();

    final rawErrors = json['errors'];
    final parsedErrors = rawErrors is List
        ? rawErrors
            .map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty && e.trim() != 'string')
            .toList()
        : <String>[];

    return AuthResponse(
      success: json['success'] is bool ? json['success'] as bool : token.isNotEmpty,
      message: (json['message'] ?? '').toString(),
      accessToken: token,
      refreshToken: json['refreshToken']?.toString(),
      email: (json['email'] ?? json['username'] ?? fallbackEmail)?.toString(),
      errors: parsedErrors,
    );
  }
}