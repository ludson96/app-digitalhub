class CategoryEntity {
  final String id;
  final String name;
  final String slug;
  final String? description;

  const CategoryEntity({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
  });
}

class ProductEntity {
  final String id;
  final String name;
  final String slug;
  final String description;
  final int price; // Em centavos inteiros (ex: 4990)
  final String imageUrl;
  final String? fileKey;
  final bool isActive;
  final String categoryId;
  final CategoryEntity? category;

  const ProductEntity({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.fileKey,
    required this.isActive,
    required this.categoryId,
    this.category,
  });
}
