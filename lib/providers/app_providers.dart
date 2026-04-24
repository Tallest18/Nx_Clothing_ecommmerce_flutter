import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/cart_item_model.dart';
import '../services/auth_service.dart';
import '../services/product_service.dart';
import '../services/order_service.dart';
import '../services/payment_service.dart';

// ─── Services ────────────────────────────────────────────────────────────────

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final productServiceProvider = Provider<ProductService>((ref) => ProductService());
final orderServiceProvider = Provider<OrderService>((ref) => OrderService());
final paymentServiceProvider = Provider<PaymentService>((ref) => PaymentService());

// ─── Auth State ──────────────────────────────────────────────────────────────

final currentUserProvider = StateProvider<UserModel?>((ref) => null);

// ─── Products ────────────────────────────────────────────────────────────────

final selectedCategoryProvider = StateProvider<String>((ref) => '');

final productsStreamProvider = StreamProvider<List<ProductModel>>((ref) {
  final category = ref.watch(selectedCategoryProvider);
  return ref.read(productServiceProvider).getProductsStream(
        category: category.isEmpty ? null : category,
      );
});

// ─── Favorites ───────────────────────────────────────────────────────────────

final favoritesStreamProvider = StreamProvider<List<ProductModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();
  return ref.read(productServiceProvider).getFavoritesStream(user.uid);
});

// ─── Cart ─────────────────────────────────────────────────────────────────

final cartStreamProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();
  return ref.read(productServiceProvider).getCartStream(user.uid);
});

final cartCountProvider = Provider<int>((ref) {
  final cart = ref.watch(cartStreamProvider);
  return cart.when(data: (items) => items.length, loading: () => 0, error: (_, __) => 0);
});

// ─── Orders ───────────────────────────────────────────────────────────────

final userOrdersStreamProvider = StreamProvider<List<OrderModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();
  return ref.read(orderServiceProvider).getUserOrdersStream(user.uid);
});

final allOrdersStreamProvider = StreamProvider<List<OrderModel>>((ref) {
  return ref.read(orderServiceProvider).getAllOrdersStream();
});

// ─── Payment Methods ──────────────────────────────────────────────────────

final paymentMethodsStreamProvider =
    StreamProvider<List<PaymentMethodModel>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();
  return ref.read(paymentServiceProvider).getPaymentMethodsStream(user.uid);
});

// ─── Search ───────────────────────────────────────────────────────────────

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider =
    FutureProvider<List<ProductModel>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return [];
  return ref.read(productServiceProvider).searchProducts(query);
});
