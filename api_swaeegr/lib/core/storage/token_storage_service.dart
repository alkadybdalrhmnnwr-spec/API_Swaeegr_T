import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class TokenStorageService extends GetxService {
  late final GetStorage _box;

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userEmailKey = 'user_email';

  Future<TokenStorageService> init() async {
    await GetStorage.init();
    _box = GetStorage();
    return this;
  }

  String? get accessToken => _box.read<String>(_accessTokenKey);
  String? get refreshToken => _box.read<String>(_refreshTokenKey);
  String? get userEmail => _box.read<String>(_userEmailKey);

  bool get hasValidSession =>
      accessToken != null && accessToken!.trim().isNotEmpty;

  Future<void> saveSession({
    required String accessToken,
    String? refreshToken,
    String? userEmail,
  }) async {
    await _box.write(_accessTokenKey, accessToken);
    if (refreshToken != null) {
      await _box.write(_refreshTokenKey, refreshToken);
    }
    if (userEmail != null) {
      await _box.write(_userEmailKey, userEmail);
    }
  }

  Future<void> updateAccessToken(String newAccessToken) async {
    await _box.write(_accessTokenKey, newAccessToken);
  }

  Future<void> clearSession() async {
    await _box.remove(_accessTokenKey);
    await _box.remove(_refreshTokenKey);
    await _box.remove(_userEmailKey);
  }
}