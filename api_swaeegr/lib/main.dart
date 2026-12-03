import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/network/dio_client.dart';
import 'core/storage/token_storage_service.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = await Get.putAsync(() => TokenStorageService().init());
  Get.put(DioClient(tokenStorage));

  final initialRoute =
      tokenStorage.hasValidSession ? AppRoutes.categories : AppRoutes.login;

  runApp(
    GetMaterialApp(
      title: 'Week 6 Categories App',
      debugShowCheckedModeBanner: false,
      initialRoute: initialRoute,
      getPages: AppPages.pages,
    ),
  );
}