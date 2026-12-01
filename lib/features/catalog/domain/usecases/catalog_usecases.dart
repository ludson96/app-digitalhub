import '../entities/product_entity.dart';
import '../repositories/catalog_repository.dart';

class GetProductsUseCase {
  final CatalogRepository _repository;
  GetProductsUseCase(this._repository);

  Future<List<ProductEntity>> call({
    int page = 1,
    int limit = 20,
    String? search,
    String? categoryId,
  }) {
    return _repository.getProducts(
      page: page,
      limit: limit,
      search: search,
      categoryId: categoryId,
    );
  }
}

class GetCategoriesUseCase {
  final CatalogRepository _repository;
  GetCategoriesUseCase(this._repository);

  Future<List<CategoryEntity>> call() => _repository.getCategories();
}

class GetProductBySlugUseCase {
  final CatalogRepository _repository;
  GetProductBySlugUseCase(this._repository);

  Future<ProductEntity> call(String slug) => _repository.getProductBySlug(slug);
}

class CreateProductUseCase {
  final CatalogRepository _repository;
  CreateProductUseCase(this._repository);

  Future<ProductEntity> call({
    required String name,
    required String description,
    required int price,
    required String imageUrl,
    required String categoryId,
    required String fileKey,
  }) {
    return _repository.createProduct(
      name: name,
      description: description,
      price: price,
      imageUrl: imageUrl,
      categoryId: categoryId,
      fileKey: fileKey,
    );
  }
}
