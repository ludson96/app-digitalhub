import '../../../catalog/domain/entities/product_entity.dart';

class MyProductAccessEntity {
  final String id;
  final String userId;
  final String productId;
  final DateTime grantedAt;
  final ProductEntity? product;

  const MyProductAccessEntity({
    required this.id,
    required this.userId,
    required this.productId,
    required this.grantedAt,
    this.product,
  });
}
