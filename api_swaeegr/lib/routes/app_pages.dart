import 'package:get/get.dart';
import '../core/network/dio_client.dart';
import '../core/storage/token_storage_service.dart';
import '../features/auth/data/repositories/auth_repository.dart';
import '../features/auth/middleware/auth_guard_middleware.dart';
import '../features/auth/presentation/controllers/auth_controller.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/register_page.dart';
import '../features/categories/data/repositories/category_repository.dart';
import '../features/categories/presentation/controllers/category_controller.dart';
import '../features/categories/presentation/pages/categories_page.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut(
          () => AuthController(
            AuthRepository(Get.find<DioClient>().dio),
            Get.find<TokenStorageService>(),
          ),
        );
      }),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
      binding: BindingsBuilder(() {
        Get.lazyPut(
          () => AuthController(
            AuthRepository(Get.find<DioClient>().dio),
            Get.find<TokenStorageService>(),
          ),
        );
      }),
    ),
    GetPage(
      name: AppRoutes.categories,
      page: () => const CategoriesPage(),
      middlewares: [AuthGuardMiddleware()],
      binding: BindingsBuilder(() {
        final dio = Get.find<DioClient>().dio;
        Get.lazyPut(() => CategoryController(CategoryRepository(dio)));
        Get.lazyPut(
          () => AuthController(
            AuthRepository(dio),
            Get.find<TokenStorageService>(),
          ),
        );
      }),
    ),
  ];
}