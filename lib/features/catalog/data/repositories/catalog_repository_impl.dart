import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../datasources/catalog_remote_datasource.dart';

class CatalogRepositoryImpl implements CatalogRepository {
  final CatalogRemoteDataSource _remoteDataSource;
  CatalogRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<CategoryEntity>> getCategories() => _remoteDataSource.getCategories();

  @override
  Future<List<ProductEntity>> getProducts({
    int page = 1,
    int limit = 20,
    String? search,
    String? categoryId,
  }) => _remoteDataSource.getProducts(
        page: page,
        limit: limit,
        search: search,
        categoryId: categoryId,
      );

  @override
  Future<ProductEntity> getProductBySlug(String slug) => _remoteDataSource.getProductBySlug(slug);

  @override
  Future<ProductEntity> createProduct({
    required String name,
    required String description,
    required int price,
    required String imageUrl,
    required String categoryId,
    required String fileKey,
  }) => _remoteDataSource.createProduct(
        name: name,
        description: description,
        price: price,
        imageUrl: imageUrl,
        categoryId: categoryId,
        fileKey: fileKey,
      );
}
