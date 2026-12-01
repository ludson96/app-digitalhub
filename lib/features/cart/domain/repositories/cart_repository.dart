import '../entities/cart_entity.dart';

abstract class CartRepository {
  Future<CartEntity> getCart();
  Future<void> addItem(String productId);
  Future<void> removeItem(String itemId);
}
