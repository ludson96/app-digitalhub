import 'package:dio/dio.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/product_model.dart';

abstract class CatalogRemoteDataSource {
  Future<List<CategoryModel>> getCategories();
  Future<List<ProductModel>> getProducts({
    int page = 1,
    int limit = 20,
    String? search,
    String? categoryId,
  });
  Future<ProductModel> getProductBySlug(String slug);
  Future<ProductModel> createProduct({
    required String name,
    required String description,
    required int price,
    required String imageUrl,
    required String categoryId,
    required String fileKey,
  });
}

class CatalogRemoteDataSourceImpl implements CatalogRemoteDataSource {
  final Dio _dio;
  CatalogRemoteDataSourceImpl(this._dio);

  @override
  Future<List<CategoryModel>> getCategories() async {
    final response = await _dio.get(ApiEndpoints.categories);
    if (response.statusCode == 200) {
      final list = response.data as List;
      return list.map((item) => CategoryModel.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception('Falha ao carregar categorias');
  }

  @override
  Future<List<ProductModel>> getProducts({
    int page = 1,
    int limit = 20,
    String? search,
    String? categoryId,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
    };
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (categoryId != null && categoryId.isNotEmpty) queryParams['categorySlug'] = categoryId;

    final response = await _dio.get(ApiEndpoints.products, queryParameters: queryParams);
    if (response.statusCode == 200) {
      final dynamic data = response.data;
      final List items = data is Map ? (data['items'] ?? data['data'] ?? []) : (data as List);
      return items.map((item) => ProductModel.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception('Falha ao carregar produtos');
  }

  @override
  Future<ProductModel> getProductBySlug(String slug) async {
    final response = await _dio.get(ApiEndpoints.productBySlug(slug));
    if (response.statusCode == 200) {
      return ProductModel.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Produto não encontrado');
  }

  @override
  Future<ProductModel> createProduct({
    required String name,
    required String description,
    required int price,
    required String imageUrl,
    required String categoryId,
    required String fileKey,
  }) async {
    final response = await _dio.post(
      ApiEndpoints.products,
      data: {
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'categoryId': categoryId,
        'fileKey': fileKey,
      },
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return ProductModel.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Falha ao cadastrar produto');
  }
}
