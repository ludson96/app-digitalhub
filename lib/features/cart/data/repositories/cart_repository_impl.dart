import '../../domain/entities/cart_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_remote_datasource.dart';

class CartRepositoryImpl implements CartRepository {
  final CartRemoteDataSource _remoteDataSource;
  CartRepositoryImpl(this._remoteDataSource);

  @override
  Future<CartEntity> getCart() => _remoteDataSource.getCart();

  @override
  Future<void> addItem(String productId) => _remoteDataSource.addItem(productId);

  @override
  Future<void> removeItem(String itemId) => _remoteDataSource.removeItem(itemId);
}
