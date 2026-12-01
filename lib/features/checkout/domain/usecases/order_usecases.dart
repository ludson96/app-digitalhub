import '../entities/order_entity.dart';
import '../repositories/order_repository.dart';

class CheckoutUseCase {
  final OrderRepository _repository;
  CheckoutUseCase(this._repository);

  Future<OrderEntity> call() => _repository.checkout();
}

class GetOrdersUseCase {
  final OrderRepository _repository;
  GetOrdersUseCase(this._repository);

  Future<List<OrderEntity>> call() => _repository.getOrders();
}

class GetOrderByIdUseCase {
  final OrderRepository _repository;
  GetOrderByIdUseCase(this._repository);

  Future<OrderEntity> call(String id) => _repository.getOrderById(id);
}

class InitiatePaymentUseCase {
  final OrderRepository _repository;
  InitiatePaymentUseCase(this._repository);

  Future<PaymentInitiationResult> call({
    required String orderId,
    required String method,
    Map<String, dynamic>? cardData,
  }) {
    return _repository.initiatePayment(
      orderId: orderId,
      method: method,
      cardData: cardData,
    );
  }
}

class GetPaymentStatusUseCase {
  final OrderRepository _repository;
  GetPaymentStatusUseCase(this._repository);

  Future<String> call(String paymentId) => _repository.getPaymentStatus(paymentId);
}

class SimulatePaymentUseCase {
  final OrderRepository _repository;
  SimulatePaymentUseCase(this._repository);

  Future<void> call(String externalId) => _repository.simulatePaymentApproval(externalId);
}
