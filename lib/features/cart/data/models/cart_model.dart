import '../../../catalog/data/models/product_model.dart';
import '../../domain/entities/cart_entity.dart';

class CartItemModel extends CartItemEntity {
  const CartItemModel({
    required super.id,
    required super.cartId,
    required super.productId,
    required super.quantity,
    super.product,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    ProductModel? product;
    if (json['product'] != null) {
      product = ProductModel.fromJson(json['product'] as Map<String, dynamic>);
    } else if (json['productName'] != null || json['unitPrice'] != null) {
      product = ProductModel(
        id: json['productId'] as String? ?? '',
        name: json['productName'] as String? ?? 'Produto Digital',
        slug: json['slug'] as String? ?? '',
        description: '',
        price: json['unitPrice'] as int? ?? 0,
        imageUrl: json['imageUrl'] as String? ?? '',
        isActive: true,
        categoryId: '',
      );
    }

    return CartItemModel(
      id: json['id'] as String? ?? json['productId'] as String? ?? '',
      cartId: json['cartId'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 1,
      product: product,
    );
  }
}

class CartModel extends CartEntity {
  const CartModel({
    required super.id,
    required super.userId,
    required super.items,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List? ?? [];
    return CartModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      items: rawItems.map((i) => CartItemModel.fromJson(i as Map<String, dynamic>)).toList(),
    );
  }
}
