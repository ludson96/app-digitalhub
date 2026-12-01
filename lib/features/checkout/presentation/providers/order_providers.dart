import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/order_remote_datasource.dart';
import '../../data/repositories/order_repository_impl.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/repositories/order_repository.dart';
import '../../domain/usecases/order_usecases.dart';

final orderRemoteDataSourceProvider = Provider<OrderRemoteDataSource>((ref) {
  return OrderRemoteDataSourceImpl(ref.watch(dioProvider));
});

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepositoryImpl(ref.watch(orderRemoteDataSourceProvider));
});

final checkoutUseCaseProvider = Provider<CheckoutUseCase>((ref) {
  return CheckoutUseCase(ref.watch(orderRepositoryProvider));
});

final getOrdersUseCaseProvider = Provider<GetOrdersUseCase>((ref) {
  return GetOrdersUseCase(ref.watch(orderRepositoryProvider));
});

final getOrderByIdUseCaseProvider = Provider<GetOrderByIdUseCase>((ref) {
  return GetOrderByIdUseCase(ref.watch(orderRepositoryProvider));
});

final initiatePaymentUseCaseProvider = Provider<InitiatePaymentUseCase>((ref) {
  return InitiatePaymentUseCase(ref.watch(orderRepositoryProvider));
});

final getPaymentStatusUseCaseProvider = Provider<GetPaymentStatusUseCase>((ref) {
  return GetPaymentStatusUseCase(ref.watch(orderRepositoryProvider));
});

final simulatePaymentUseCaseProvider = Provider<SimulatePaymentUseCase>((ref) {
  return SimulatePaymentUseCase(ref.watch(orderRepositoryProvider));
});

// Lista de Pedidos
final ordersListProvider = FutureProvider<List<OrderEntity>>((ref) async {
  return ref.watch(getOrdersUseCaseProvider)();
});

// Detalhes do Pedido por Id
final orderDetailsProvider = FutureProvider.family<OrderEntity, String>((ref, id) async {
  return ref.watch(getOrderByIdUseCaseProvider)(id);
});
