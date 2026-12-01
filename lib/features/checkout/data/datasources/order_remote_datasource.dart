import 'package:dio/dio.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/order_model.dart';

abstract class OrderRemoteDataSource {
  Future<OrderModel> checkout();
  Future<List<OrderModel>> getOrders();
  Future<OrderModel> getOrderById(String orderId);
  Future<PaymentInitiationModel> initiatePayment({
    required String orderId,
    required String method,
    Map<String, dynamic>? cardData,
  });
  Future<String> getPaymentStatus(String paymentId);
  Future<void> simulatePaymentApproval(String externalId);
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  final Dio _dio;
  OrderRemoteDataSourceImpl(this._dio);

  @override
  Future<OrderModel> checkout() async {
    final response = await _dio.post(ApiEndpoints.checkout);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return OrderModel.fromJson(response.data as Map<String, dynamic>);
    }
    final msg = response.data?['message'] ?? 'Falha ao finalizar pedido';
    throw Exception(msg is List ? msg.join(', ') : msg);
  }

  @override
  Future<List<OrderModel>> getOrders() async {
    final response = await _dio.get(ApiEndpoints.orders);
    if (response.statusCode == 200) {
      final List list = response.data is List ? response.data : (response.data['items'] ?? []);
      return list.map((item) => OrderModel.fromJson(item as Map<String, dynamic>)).toList();
    }
    throw Exception('Falha ao obter histórico de pedidos');
  }

  @override
  Future<OrderModel> getOrderById(String orderId) async {
    final response = await _dio.get(ApiEndpoints.orderById(orderId));
    if (response.statusCode == 200) {
      return OrderModel.fromJson(response.data as Map<String, dynamic>);
    }
    throw Exception('Pedido não encontrado');
  }

  @override
  Future<PaymentInitiationModel> initiatePayment({
    required String orderId,
    required String method,
    Map<String, dynamic>? cardData,
  }) async {
    final body = <String, dynamic>{
      'orderId': orderId,
      'paymentMethod': method,
      'creditCard': ?cardData,
    };

    final response = await _dio.post(ApiEndpoints.initiatePayment, data: body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return PaymentInitiationModel.fromJson(response.data as Map<String, dynamic>);
    }
    final msg = response.data?['message'] ?? 'Falha ao processar pagamento';
    throw Exception(msg is List ? msg.join(', ') : msg);
  }

  @override
  Future<String> getPaymentStatus(String paymentId) async {
    final response = await _dio.get(ApiEndpoints.paymentStatus(paymentId));
    if (response.statusCode == 200) {
      return (response.data['status'] ?? 'PENDING') as String;
    }
    throw Exception('Falha ao consultar status do pagamento');
  }

  @override
  Future<void> simulatePaymentApproval(String externalId) async {
    final response = await _dio.post(
      ApiEndpoints.paymentWebhook,
      data: {
        'externalId': externalId,
        'status': 'APPROVED',
      },
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Falha ao simular aprovação do pagamento');
    }
  }
}
