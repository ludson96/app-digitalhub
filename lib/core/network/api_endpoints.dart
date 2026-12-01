class ApiEndpoints {
  ApiEndpoints._();

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String me = '/auth/me';

  // Categories
  static const String categories = '/categories';

  // Products
  static const String products = '/products';
  static String productBySlug(String slug) => '/products/$slug';

  // Cart
  static const String cart = '/cart';
  static const String cartItems = '/cart/items';
  static String cartItemById(String id) => '/cart/items/$id';

  // Orders
  static const String checkout = '/orders/checkout';
  static const String orders = '/orders';
  static String orderById(String id) => '/orders/$id';

  // Payments
  static const String initiatePayment = '/payments';
  static String paymentStatus(String orderId) => '/payments/order/$orderId/status';
  static const String paymentWebhook = '/payments/webhook';

  // Downloads
  static const String myDownloads = '/downloads/my-products';
  static String downloadProduct(String productId) => '/downloads/$productId';
}
