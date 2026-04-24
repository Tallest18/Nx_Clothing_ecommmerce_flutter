import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../models/product_model.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final _uuid = const Uuid();

  // ─── Products ────────────────────────────────────────────────────────────────

  Stream<List<ProductModel>> getProductsStream({String? category}) {
    Query query = _firestore
        .collection('products')
        .orderBy('createdAt', descending: true);
    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }
    return query.snapshots().map((snap) => snap.docs
        .map((d) => ProductModel.fromMap(d.data() as Map<String, dynamic>, d.id))
        .toList());
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    final snap = await _firestore
        .collection('products')
        .orderBy('name')
        .startAt([query]).endAt(['$query\uf8ff']).get();
    return snap.docs
        .map((d) => ProductModel.fromMap(d.data(), d.id))
        .toList();
  }

  Future<String> uploadProductImage(File image) async {
    final ref = _storage.ref().child('products/${_uuid.v4()}');
    await ref.putFile(image);
    return await ref.getDownloadURL();
  }

  Future<void> addProduct(ProductModel product) async {
    await _firestore.collection('products').add(product.toMap());
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    await _firestore.collection('products').doc(id).update(data);
  }

  Future<void> deleteProduct(String id) async {
    await _firestore.collection('products').doc(id).delete();
  }

  // ─── Favorites ───────────────────────────────────────────────────────────────

  Stream<List<ProductModel>> getFavoritesStream(String userId) {
    return _firestore
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .asyncMap((snap) async {
      final productIds = snap.docs.map((d) => d['productId'] as String).toList();
      if (productIds.isEmpty) return [];
      final products = <ProductModel>[];
      for (final pid in productIds) {
        final pdoc = await _firestore.collection('products').doc(pid).get();
        if (pdoc.exists) {
          products.add(ProductModel.fromMap(pdoc.data()!, pdoc.id));
        }
      }
      return products;
    });
  }

  Future<bool> isFavorite(String userId, String productId) async {
    final snap = await _firestore
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .where('productId', isEqualTo: productId)
        .get();
    return snap.docs.isNotEmpty;
  }

  Future<void> toggleFavorite(String userId, String productId) async {
    final snap = await _firestore
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .where('productId', isEqualTo: productId)
        .get();
    if (snap.docs.isNotEmpty) {
      await snap.docs.first.reference.delete();
    } else {
      await _firestore.collection('favorites').add({
        'userId': userId,
        'productId': productId,
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  // ─── Cart ─────────────────────────────────────────────────────────────────

  Stream<List<Map<String, dynamic>>> getCartStream(String userId) {
    return _firestore
        .collection('cart')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => {'id': d.id, ...d.data()})
            .toList());
  }

  Future<void> addToCart(String userId, Map<String, dynamic> item) async {
    await _firestore.collection('cart').add({'userId': userId, ...item});
  }

  Future<void> removeFromCart(String cartItemId) async {
    await _firestore.collection('cart').doc(cartItemId).delete();
  }

  Future<void> updateCartQuantity(String cartItemId, int quantity) async {
    await _firestore
        .collection('cart')
        .doc(cartItemId)
        .update({'quantity': quantity});
  }

  Future<void> clearCart(String userId) async {
    final snap = await _firestore
        .collection('cart')
        .where('userId', isEqualTo: userId)
        .get();
    for (final doc in snap.docs) {
      await doc.reference.delete();
    }
  }
}
