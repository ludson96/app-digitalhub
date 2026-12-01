class OrderItemEntity {
  final String id;
  final String orderId;
  final String productId;
  final String productName;
  final int unitPrice;
  final int quantity;
  final int subtotal;

  const OrderItemEntity({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
  });
}

class OrderEntity {
  final String id;
  final String userId;
  final int totalAmount;
  final String status; // PENDING | PAID | CANCELLED | FAILED
  final DateTime createdAt;
  final List<OrderItemEntity> items;

  const OrderEntity({
    required this.id,
    required this.userId,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    required this.items,
  });
}

class PaymentInitiationResult {
  final String paymentId;
  final String externalId;
  final String orderId;
  final String status;
  final String method;
  final String? pixQrCode;
  final String? pixKey;
  final String? boletoBarcode;

  const PaymentInitiationResult({
    required this.paymentId,
    required this.externalId,
    required this.orderId,
    required this.status,
    required this.method,
    this.pixQrCode,
    this.pixKey,
    this.boletoBarcode,
  });
}
