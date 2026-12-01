import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/admin/presentation/pages/admin_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/catalog/presentation/pages/catalog_page.dart';
import '../../features/catalog/presentation/pages/product_detail_page.dart';
import '../../features/checkout/presentation/pages/checkout_page.dart';
import '../../features/downloads/presentation/pages/my_downloads_page.dart';
import '../../features/orders/presentation/pages/orders_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    initialLocation: '/catalog',
    redirect: (BuildContext context, GoRouterState state) {
      final isAuth = authState.isAuthenticated;
      final isAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/register';

      // Rotas protegidas
      final protectedRoutes = ['/cart', '/checkout', '/orders', '/my-downloads', '/admin'];
      final isProtected = protectedRoutes.any((r) => state.matchedLocation.startsWith(r));

      if (!isAuth && isProtected) {
        return '/login';
      }

      if (isAuth && isAuthRoute) {
        return '/catalog';
      }

      // Restrição para área Admin
      if (state.matchedLocation.startsWith('/admin') && authState.user?.isAdmin != true) {
        return '/catalog';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/catalog',
        builder: (context, state) => const CatalogPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/products/:slug',
        builder: (context, state) {
          final slug = state.pathParameters['slug'] ?? '';
          return ProductDetailPage(slug: slug);
        },
      ),
      GoRoute(
        path: '/cart',
        builder: (context, state) => const CartPage(),
      ),
      GoRoute(
        path: '/checkout/:orderId',
        builder: (context, state) {
          final orderId = state.pathParameters['orderId'] ?? '';
          return CheckoutPage(orderId: orderId);
        },
      ),
      GoRoute(
        path: '/orders',
        builder: (context, state) => const OrdersPage(),
      ),
      GoRoute(
        path: '/my-downloads',
        builder: (context, state) => const MyDownloadsPage(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminPage(),
      ),
    ],
  );
});
