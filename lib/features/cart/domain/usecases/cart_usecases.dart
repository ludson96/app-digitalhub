import '../entities/cart_entity.dart';
import '../repositories/cart_repository.dart';

class GetCartUseCase {
  final CartRepository _repository;
  GetCartUseCase(this._repository);

  Future<CartEntity> call() => _repository.getCart();
}

class AddCartItemUseCase {
  final CartRepository _repository;
  AddCartItemUseCase(this._repository);

  Future<void> call(String productId) => _repository.addItem(productId);
}

class RemoveCartItemUseCase {
  final CartRepository _repository;
  RemoveCartItemUseCase(this._repository);

  Future<void> call(String itemId) => _repository.removeItem(itemId);
}
