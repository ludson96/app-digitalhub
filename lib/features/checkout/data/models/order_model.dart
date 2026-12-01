import '../../domain/entities/order_entity.dart';

class OrderItemModel extends OrderItemEntity {
  const OrderItemModel({
    required super.id,
    required super.orderId,
    required super.productId,
    required super.productName,
    required super.unitPrice,
    required super.quantity,
    required super.subtotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] as String? ?? '',
      orderId: json['orderId'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      unitPrice: json['unitPrice'] as int? ?? 0,
      quantity: json['quantity'] as int? ?? 1,
      subtotal: json['subtotal'] as int? ?? 0,
    );
  }
}

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.userId,
    required super.totalAmount,
    required super.status,
    required super.createdAt,
    required super.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List? ?? [];
    return OrderModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      totalAmount: json['totalAmount'] as int? ?? 0,
      status: json['status'] as String? ?? 'PENDING',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      items: rawItems.map((i) => OrderItemModel.fromJson(i as Map<String, dynamic>)).toList(),
    );
  }
}

class PaymentInitiationModel extends PaymentInitiationResult {
  const PaymentInitiationModel({
    required super.paymentId,
    required super.externalId,
    required super.orderId,
    required super.status,
    required super.method,
    super.pixQrCode,
    super.pixKey,
    super.boletoBarcode,
  });

  factory PaymentInitiationModel.fromJson(Map<String, dynamic> json) {
    return PaymentInitiationModel(
      paymentId: json['paymentId'] as String? ?? json['id'] as String? ?? '',
      externalId: json['externalId'] as String? ?? '',
      orderId: json['orderId'] as String? ?? '',
      status: json['status'] as String? ?? 'PENDING',
      method: json['paymentMethod'] as String? ?? json['method'] as String? ?? '',
      pixQrCode: json['pixQrCode'] as String? ?? json['qrCode'] as String? ?? json['pixKey'] as String?,
      pixKey: json['pixKey'] as String? ?? json['copyPaste'] as String? ?? json['pixQrCode'] as String?,
      boletoBarcode: json['barcode'] as String? ?? json['boletoBarcode'] as String?,
    );
  }
}
