import 'package:dio/dio.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/cart_model.dart';

abstract class CartRemoteDataSource {
  Future<CartModel> getCart();
  Future<void> addItem(String productId);
  Future<void> removeItem(String itemId);
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final Dio _dio;
  CartRemoteDataSourceImpl(this._dio);

  @override
  Future<CartModel> getCart() async {
    final response = await _dio.get(ApiEndpoints.cart);
    if (response.statusCode == 200) {
      return CartModel.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Falha ao obter itens do carrinho');
  }

  @override
  Future<void> addItem(String productId) async {
    final response = await _dio.post(
      ApiEndpoints.cartItems,
      data: {'productId': productId},
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      final msg = response.data?['message'] ?? 'Não foi possível adicionar ao carrinho';
      throw Exception(msg is List ? msg.join(', ') : msg);
    }
  }

  @override
  Future<void> removeItem(String itemId) async {
    final response = await _dio.delete(ApiEndpoints.cartItemById(itemId));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Falha ao remover item do carrinho');
    }
  }
}
