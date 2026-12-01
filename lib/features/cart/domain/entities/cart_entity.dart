import '../../../catalog/domain/entities/product_entity.dart';

class CartItemEntity {
  final String id;
  final String cartId;
  final String productId;
  final int quantity;
  final ProductEntity? product;

  const CartItemEntity({
    required this.id,
    required this.cartId,
    required this.productId,
    required this.quantity,
    this.product,
  });
}

class CartEntity {
  final String id;
  final String userId;
  final List<CartItemEntity> items;

  const CartEntity({
    required this.id,
    required this.userId,
    required this.items,
  });

  int get totalAmount => items.fold(
        0,
        (sum, item) => sum + ((item.product?.price ?? 0) * item.quantity),
      );

  int get itemCount => items.length;
}
