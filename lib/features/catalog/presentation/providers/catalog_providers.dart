import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/catalog_remote_datasource.dart';
import '../../data/repositories/catalog_repository_impl.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../../domain/usecases/catalog_usecases.dart';

// Providers de Injeção
final catalogRemoteDataSourceProvider = Provider<CatalogRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return CatalogRemoteDataSourceImpl(dio);
});

final catalogRepositoryProvider = Provider<CatalogRepository>((ref) {
  final dataSource = ref.watch(catalogRemoteDataSourceProvider);
  return CatalogRepositoryImpl(dataSource);
});

final getProductsUseCaseProvider = Provider<GetProductsUseCase>((ref) {
  return GetProductsUseCase(ref.watch(catalogRepositoryProvider));
});

final getCategoriesUseCaseProvider = Provider<GetCategoriesUseCase>((ref) {
  return GetCategoriesUseCase(ref.watch(catalogRepositoryProvider));
});

final getProductBySlugUseCaseProvider = Provider<GetProductBySlugUseCase>((ref) {
  return GetProductBySlugUseCase(ref.watch(catalogRepositoryProvider));
});

final createProductUseCaseProvider = Provider<CreateProductUseCase>((ref) {
  return CreateProductUseCase(ref.watch(catalogRepositoryProvider));
});

// Categories Provider
final categoriesProvider = FutureProvider<List<CategoryEntity>>((ref) async {
  final useCase = ref.watch(getCategoriesUseCaseProvider);
  return useCase();
});

// Catalog State
class CatalogFilterState {
  final String? selectedCategoryId;
  final String searchQuery;

  const CatalogFilterState({
    this.selectedCategoryId,
    this.searchQuery = '',
  });

  CatalogFilterState copyWith({
    String? Function()? selectedCategoryId,
    String? searchQuery,
  }) {
    return CatalogFilterState(
      selectedCategoryId: selectedCategoryId != null ? selectedCategoryId() : this.selectedCategoryId,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class CatalogFilterNotifier extends StateNotifier<CatalogFilterState> {
  CatalogFilterNotifier() : super(const CatalogFilterState());

  void setCategory(String? categoryId) {
    state = state.copyWith(selectedCategoryId: () => categoryId);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }
}

final catalogFilterProvider =
    StateNotifierProvider<CatalogFilterNotifier, CatalogFilterState>((ref) {
  return CatalogFilterNotifier();
});

// Lista de Produtos
final productsListProvider = FutureProvider<List<ProductEntity>>((ref) async {
  final filters = ref.watch(catalogFilterProvider);
  final useCase = ref.watch(getProductsUseCaseProvider);

  return useCase(
    search: filters.searchQuery.isNotEmpty ? filters.searchQuery : null,
    categoryId: filters.selectedCategoryId,
  );
});

// Detalhes do Produto por Slug
final productDetailProvider =
    FutureProvider.family<ProductEntity, String>((ref, slug) async {
  final useCase = ref.watch(getProductBySlugUseCaseProvider);
  return useCase(slug);
});
