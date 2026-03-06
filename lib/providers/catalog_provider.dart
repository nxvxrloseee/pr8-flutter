import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';

class CatalogProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<Product> _products = [];
  List<Product> get products => _products;

  StreamSubscription? _sub;

  CatalogProvider() {
    _sub = _firestoreService.streamProducts().listen((products) {
      _products = products;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
