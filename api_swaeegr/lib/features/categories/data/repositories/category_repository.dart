import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/api_error_handler.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final Dio _dio;

  CategoryRepository(this._dio);

  Future<List<CategoryModel>> getCategories() async {
    try {
      final response = await _dio.get(ApiConstants.categoriesEndpoint);
      final rawData = response.data;

      final List list = rawData is List
          ? rawData
          : (rawData is Map<String, dynamic> && rawData['items'] is List)
              ? rawData['items'] as List
              : [];

      return list
          .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  Future<void> addCategory(String name) async {
    try {
      await _dio.post(
        ApiConstants.categoriesEndpoint,
        data: {'name': name.trim()},
      );
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  Future<void> updateCategory(int id, String name) async {
    try {
      await _dio.put(
        '${ApiConstants.categoriesEndpoint}/$id',
        data: {
          'id': id,
          'name': name.trim(),
        },
      );
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }

  Future<void> deleteCategory(int id) async {
    try {
      await _dio.delete('${ApiConstants.categoriesEndpoint}/$id');
    } catch (e) {
      throw ApiErrorHandler.handle(e);
    }
  }
}