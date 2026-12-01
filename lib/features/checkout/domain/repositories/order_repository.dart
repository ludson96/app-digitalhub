import '../entities/order_entity.dart';

abstract class OrderRepository {
  Future<OrderEntity> checkout();
  Future<List<OrderEntity>> getOrders();
  Future<OrderEntity> getOrderById(String orderId);
  Future<PaymentInitiationResult> initiatePayment({
    required String orderId,
    required String method, // PIX | BOLETO | CREDIT_CARD
    Map<String, dynamic>? cardData,
  });
  Future<String> getPaymentStatus(String paymentId);
  Future<void> simulatePaymentApproval(String externalId);
}
