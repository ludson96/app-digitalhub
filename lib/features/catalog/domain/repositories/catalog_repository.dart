import '../entities/product_entity.dart';

abstract class CatalogRepository {
  Future<List<CategoryEntity>> getCategories();
  Future<List<ProductEntity>> getProducts({
    int page = 1,
    int limit = 20,
    String? search,
    String? categoryId,
  });
  Future<ProductEntity> getProductBySlug(String slug);
  Future<ProductEntity> createProduct({
    required String name,
    required String description,
    required int price,
    required String imageUrl,
    required String categoryId,
    required String fileKey,
  });
}
