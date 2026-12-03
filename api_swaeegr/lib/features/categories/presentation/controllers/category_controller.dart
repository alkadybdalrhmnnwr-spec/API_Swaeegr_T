import 'package:get/get.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../../data/models/category_model.dart';
import '../../data/repositories/category_repository.dart';

class CategoryController extends GetxController {
  final CategoryRepository _repository;

  CategoryController(this._repository);

  final categories = <CategoryModel>[].obs;
  final isLoading = false.obs;
  final isSubmitting = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  Future<void> fetchCategories({bool showLoader = true}) async {
    if (showLoader) isLoading.value = true;
    errorMessage.value = '';
    try {
      final result = await _repository.getCategories();
      categories.assignAll(result);
    } on ApiException catch (e) {
      errorMessage.value = e.message;
    } finally {
      if (showLoader) isLoading.value = false;
    }
  }

  Future<bool> addCategory(String name) async {
    if (name.trim().isEmpty) return false;
    isSubmitting.value = true;
    try {
      await _repository.addCategory(name);
      await fetchCategories(showLoader: false);
      Get.snackbar('تمت الإضافة', 'تم إضافة القسم بنجاح',
          snackPosition: SnackPosition.BOTTOM);
      return true;
    } on ApiException catch (e) {
      Get.snackbar('خطأ', e.message, snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> updateCategory(int id, String name) async {
    if (name.trim().isEmpty) return false;
    isSubmitting.value = true;
    try {
      await _repository.updateCategory(id, name);
      await fetchCategories(showLoader: false);
      Get.snackbar('تم التعديل', 'تم تحديث اسم القسم بنجاح',
          snackPosition: SnackPosition.BOTTOM);
      return true;
    } on ApiException catch (e) {
      Get.snackbar('خطأ', e.message, snackPosition: SnackPosition.BOTTOM);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> deleteCategory(int id) async {
    isSubmitting.value = true;
    try {
      await _repository.deleteCategory(id);
      categories.removeWhere((item) => item.id == id);
      Get.snackbar('تم الحذف', 'تم حذف القسم بنجاح',
          snackPosition: SnackPosition.BOTTOM);
    } on ApiException catch (e) {
      Get.snackbar('خطأ', e.message, snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSubmitting.value = false;
    }
  }
}