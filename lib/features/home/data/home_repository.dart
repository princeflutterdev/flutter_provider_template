import 'package:dio/dio.dart';

import '../../../core/network/api_exception.dart';
import '../domain/item_model.dart';

class HomeRepository {
  HomeRepository(this._dio);

  // ignore: unused_field
  final Dio _dio;

  final List<ItemModel> _mockItems = [
    const ItemModel(
      id: 'item_1',
      title: 'Configure environment variables',
      subtitle: 'Pass API_BASE_URL via --dart-define for staging & prod.',
      isCompleted: true,
    ),
    const ItemModel(
      id: 'item_2',
      title: 'Connect live authentication endpoints',
      subtitle: 'Replace mock calls in AuthRepository with /auth/login and /me.',
      isCompleted: false,
    ),
    const ItemModel(
      id: 'item_3',
      title: 'Scaffold your first feature module',
      subtitle: 'Run ./scripts/create_feature.sh <feature_name> to start fast.',
      isCompleted: false,
    ),
  ];

  Future<List<ItemModel>> fetchItems() async {
    try {
      // TODO: Replace with live /items endpoint
      // final response = await _dio.get<List<dynamic>>('/items');
      // return response.data!
      //     .cast<Map<String, dynamic>>()
      //     .map(ItemModel.fromJson)
      //     .toList();

      await Future<void>.delayed(const Duration(milliseconds: 400));
      return List<ItemModel>.unmodifiable(_mockItems);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> toggleItem(String id) async {
    try {
      // TODO: Replace with live PATCH /items/:id endpoint
      // await _dio.patch<void>('/items/$id/toggle');

      await Future<void>.delayed(const Duration(milliseconds: 250));
      final index = _mockItems.indexWhere((item) => item.id == id);
      if (index == -1) {
        throw const ApiException(message: 'Item not found.', statusCode: 404);
      }
      final current = _mockItems[index];
      _mockItems[index] = current.copyWith(isCompleted: !current.isCompleted);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
