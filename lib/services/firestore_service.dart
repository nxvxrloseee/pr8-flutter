import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../models/cart_item.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Products ---

  Stream<List<Product>> streamProducts() {
    return _db.collection('products').snapshots().map(
      (snap) => snap.docs.map(Product.fromFirestore).toList(),
    );
  }

  // --- Cart ---

  Stream<List<CartItem>> streamCart(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('cart')
        .snapshots()
        .map((snap) => snap.docs.map(CartItem.fromFirestore).toList());
  }

  Future<void> addToCart(String uid, Product product, {int quantity = 1}) {
    final ref = _db
        .collection('users')
        .doc(uid)
        .collection('cart')
        .doc(product.id);

    return ref.set({
      'name': product.name,
      'price': product.price,
      'imageUrl': product.imageUrl,
      'quantity': FieldValue.increment(quantity),
    }, SetOptions(merge: true));
  }

  Future<void> updateCartQuantity(String uid, String productId, int quantity) {
    final ref = _db
        .collection('users')
        .doc(uid)
        .collection('cart')
        .doc(productId);

    if (quantity <= 0) return ref.delete();
    return ref.update({'quantity': quantity});
  }

  Future<void> removeFromCart(String uid, String productId) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('cart')
        .doc(productId)
        .delete();
  }
}
