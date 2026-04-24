import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item_model.dart';

class PaymentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<PaymentMethodModel>> getPaymentMethodsStream(String userId) {
    return _firestore
        .collection('paymentMethods')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => PaymentMethodModel.fromMap(d.data(), d.id))
            .toList());
  }

  Future<void> addPaymentMethod(PaymentMethodModel method) async {
    await _firestore.collection('paymentMethods').add(method.toMap());
  }

  Future<void> deletePaymentMethod(String id) async {
    await _firestore.collection('paymentMethods').doc(id).delete();
  }

  Future<bool> processPayment({
    required String paymentMethodId,
    required double amount,
  }) async {
    final doc = await _firestore
        .collection('paymentMethods')
        .doc(paymentMethodId)
        .get();
    if (!doc.exists) return false;

    final method = PaymentMethodModel.fromMap(doc.data()!, doc.id);
    if (method.balance < amount) return false; // Insufficient funds

    await _firestore.collection('paymentMethods').doc(paymentMethodId).update({
      'balance': method.balance - amount,
    });
    return true;
  }

  Future<void> addFunds(String paymentMethodId, double amount) async {
    final doc = await _firestore
        .collection('paymentMethods')
        .doc(paymentMethodId)
        .get();
    if (!doc.exists) return;
    final current = (doc.data()!['balance'] ?? 0).toDouble();
    await _firestore
        .collection('paymentMethods')
        .doc(paymentMethodId)
        .update({'balance': current + amount});
  }
}
