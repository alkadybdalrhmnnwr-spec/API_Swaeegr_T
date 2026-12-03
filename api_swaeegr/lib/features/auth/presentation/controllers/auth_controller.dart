import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../../../../core/storage/token_storage_service.dart';
import '../../../../routes/app_routes.dart';
import '../../data/repositories/auth_repository.dart';

class AuthController extends GetxController {
  final AuthRepository _repository;
  final TokenStorageService _storage;

  AuthController(this._repository, this._storage);

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final errorMessage = ''.obs;

  String get currentUserEmail => _storage.userEmail ?? '';

  void togglePasswordVisibility() => obscurePassword.toggle();

  Future<void> login() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      errorMessage.value = 'يرجى إدخال البريد الإلكتروني وكلمة المرور.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _repository.login(email: email, password: password);
      await _storage.saveSession(
        accessToken: result.accessToken,
        refreshToken: result.refreshToken,
        userEmail: result.email ?? email,
      );
      passwordController.clear();
      Get.offAllNamed(AppRoutes.categories);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      Get.snackbar('فشل تسجيل الدخول', e.message,
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    final email = emailController.text.trim();
    final password = passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      errorMessage.value = 'يرجى إدخال البريد الإلكتروني وكلمة المرور.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';
    try {
      await _repository.register(email: email, password: password);
      Get.snackbar(
        'تم إنشاء الحساب',
        'تم تسجيل الحساب بنجاح، يمكنك الآن تسجيل الدخول.',
        snackPosition: SnackPosition.BOTTOM,
      );
      Get.offNamed(AppRoutes.login);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
      Get.snackbar('فشل التسجيل', e.message,
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _storage.clearSession();
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}