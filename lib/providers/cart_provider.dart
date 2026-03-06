import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';

class CartProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<CartItem> _items = [];
  List<CartItem> get items => _items;

  int get totalItems =>
      _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      _items.fold(0.0, (sum, item) => sum + item.price * item.quantity);

  String? _uid;
  StreamSubscription? _sub;

  void setUser(String? uid) {
    if (_uid == uid) return;
    _uid = uid;
    _sub?.cancel();
    _items = [];

    if (uid != null) {
      _sub = _firestoreService.streamCart(uid).listen((items) {
        _items = items;
        notifyListeners();
      });
    } else {
      notifyListeners();
    }
  }

  Future<void> addToCart(Product product) async {
    if (_uid == null) return;
    await _firestoreService.addToCart(_uid!, product);
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    if (_uid == null) return;
    await _firestoreService.updateCartQuantity(_uid!, productId, quantity);
  }

  Future<void> removeItem(String productId) async {
    if (_uid == null) return;
    await _firestoreService.removeFromCart(_uid!, productId);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
