import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/cart_remote_datasource.dart';
import '../../data/repositories/cart_repository_impl.dart';
import '../../domain/entities/cart_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../../domain/usecases/cart_usecases.dart';

final cartRemoteDataSourceProvider = Provider<CartRemoteDataSource>((ref) {
  return CartRemoteDataSourceImpl(ref.watch(dioProvider));
});

final cartRepositoryProvider = Provider<CartRepository>((ref) {
  return CartRepositoryImpl(ref.watch(cartRemoteDataSourceProvider));
});

final getCartUseCaseProvider = Provider<GetCartUseCase>((ref) {
  return GetCartUseCase(ref.watch(cartRepositoryProvider));
});

final addCartItemUseCaseProvider = Provider<AddCartItemUseCase>((ref) {
  return AddCartItemUseCase(ref.watch(cartRepositoryProvider));
});

final removeCartItemUseCaseProvider = Provider<RemoveCartItemUseCase>((ref) {
  return RemoveCartItemUseCase(ref.watch(cartRepositoryProvider));
});

// Cart Notifier
class CartState {
  final CartEntity? cart;
  final bool isLoading;
  final String? errorMessage;

  const CartState({
    this.cart,
    this.isLoading = false,
    this.errorMessage,
  });

  CartState copyWith({
    CartEntity? cart,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CartState(
      cart: cart ?? this.cart,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class CartNotifier extends StateNotifier<CartState> {
  final GetCartUseCase _getCartUseCase;
  final AddCartItemUseCase _addCartItemUseCase;
  final RemoveCartItemUseCase _removeCartItemUseCase;

  CartNotifier({
    required GetCartUseCase getCartUseCase,
    required AddCartItemUseCase addCartItemUseCase,
    required RemoveCartItemUseCase removeCartItemUseCase,
  })  : _getCartUseCase = getCartUseCase,
        _addCartItemUseCase = addCartItemUseCase,
        _removeCartItemUseCase = removeCartItemUseCase,
        super(const CartState()) {
    loadCart();
  }

  Future<void> loadCart() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final cart = await _getCartUseCase();
      state = CartState(cart: cart, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<bool> addToCart(String productId) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _addCartItemUseCase(productId);
      await loadCart();
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return false;
    }
  }

  Future<void> removeFromCart(String itemId) async {
    try {
      await _removeCartItemUseCase(itemId);
      await loadCart();
    } catch (e) {
      state = state.copyWith(
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }
}

final cartNotifierProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier(
    getCartUseCase: ref.watch(getCartUseCaseProvider),
    addCartItemUseCase: ref.watch(addCartItemUseCaseProvider),
    removeCartItemUseCase: ref.watch(removeCartItemUseCaseProvider),
  );
});
