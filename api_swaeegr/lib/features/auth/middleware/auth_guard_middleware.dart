import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/storage/token_storage_service.dart';
import '../../../routes/app_routes.dart';

class AuthGuardMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final storage = Get.find<TokenStorageService>();
    if (!storage.hasValidSession) {
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}