import 'dart:collection';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import 'product.dart';

class WishlistController extends ChangeNotifier {
  WishlistController._() {
    // Start listening to auth changes to sync wishlist
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _syncWithFirestore(user.uid);
      } else {
        _items.clear();
        notifyListeners();
      }
    });
  }

  static final WishlistController instance = WishlistController._();
  final FirestoreService _firestoreService = FirestoreService();

  final List<Product> _items = [];

  UnmodifiableListView<Product> get items => UnmodifiableListView(_items);

  int get totalItems => _items.length;

  void _syncWithFirestore(String uid) {
    _firestoreService.getWishlistStream(uid).listen((wishlistData) {
      _items.clear();
      for (var item in wishlistData) {
        _items.add(Product.fromMap(item));
      }
      notifyListeners();
    });
  }

  bool isWishlisted(Product product) {
    return _items.any((item) => item.id == product.id);
  }

  Future<void> addProduct(Product product) async {
    if (isWishlisted(product)) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _firestoreService.addToWishlist(user.uid, product.toMap());
    } else {
      _items.add(product);
      notifyListeners();
    }
  }

  Future<void> removeProduct(Product product) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _firestoreService.removeFromWishlist(user.uid, product.id);
    } else {
      _items.removeWhere((item) => item.id == product.id);
      notifyListeners();
    }
  }

  void toggleProduct(Product product) {
    if (isWishlisted(product)) {
      removeProduct(product);
    } else {
      addProduct(product);
    }
  }
}
