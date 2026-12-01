import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../datasources/order_remote_datasource.dart';

class OrderRepositoryImpl implements OrderRepository {
  final OrderRemoteDataSource _remoteDataSource;
  OrderRepositoryImpl(this._remoteDataSource);

  @override
  Future<OrderEntity> checkout() => _remoteDataSource.checkout();

  @override
  Future<List<OrderEntity>> getOrders() => _remoteDataSource.getOrders();

  @override
  Future<OrderEntity> getOrderById(String orderId) => _remoteDataSource.getOrderById(orderId);

  @override
  Future<PaymentInitiationResult> initiatePayment({
    required String orderId,
    required String method,
    Map<String, dynamic>? cardData,
  }) => _remoteDataSource.initiatePayment(
        orderId: orderId,
        method: method,
        cardData: cardData,
      );

  @override
  Future<String> getPaymentStatus(String paymentId) => _remoteDataSource.getPaymentStatus(paymentId);

  @override
  Future<void> simulatePaymentApproval(String externalId) =>
      _remoteDataSource.simulatePaymentApproval(externalId);
}
