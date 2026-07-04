import 'dart:collection';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import 'product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, required this.quantity});

  Map<String, dynamic> toMap() {
    return {
      'product': product.toMap(),
      'quantity': quantity,
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      product: Product.fromMap(map['product']),
      quantity: map['quantity'] ?? 1,
    );
  }
}

class CartController extends ChangeNotifier {
  CartController._() {
    // Start listening to auth changes to sync cart
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _syncWithFirestore(user.uid);
      } else {
        _items.clear();
        notifyListeners();
      }
    });
  }

  static final CartController instance = CartController._();
  final FirestoreService _firestoreService = FirestoreService();

  final List<CartItem> _items = [];

  UnmodifiableListView<CartItem> get items => UnmodifiableListView(_items);

  int get totalItems {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  double get subtotal {
    return _items.fold(0.0, (sum, item) => sum + (item.product.currentPrice * item.quantity));
  }

  void _syncWithFirestore(String uid) {
    _firestoreService.getCartStream(uid).listen((cartData) {
      _items.clear();
      for (var item in cartData) {
        _items.add(CartItem.fromMap(item));
      }
      notifyListeners();
    });
  }

  Future<void> addProduct(Product product, {int quantity = 1}) async {
    if (quantity < 1) return;

    final user = FirebaseAuth.instance.currentUser;
    final existingIndex = _items.indexWhere((item) => item.product.id == product.id);

    if (user != null) {
      if (existingIndex >= 0) {
        await _firestoreService.updateCartQuantity(
          user.uid, 
          product.id, 
          _items[existingIndex].quantity + quantity
        );
      } else {
        await _firestoreService.addToCart(
          user.uid, 
          CartItem(product: product, quantity: quantity).toMap()
        );
      }
    } else {
      if (existingIndex >= 0) {
        _items[existingIndex].quantity += quantity;
      } else {
        _items.add(CartItem(product: product, quantity: quantity));
      }
      notifyListeners();
    }
  }

  Future<void> incrementAt(int index) async {
    if (index < 0 || index >= _items.length) return;

    final user = FirebaseAuth.instance.currentUser;
    final item = _items[index];

    if (user != null) {
      await _firestoreService.updateCartQuantity(user.uid, item.product.id, item.quantity + 1);
    } else {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  Future<void> decrementAt(int index) async {
    if (index < 0 || index >= _items.length) return;

    final user = FirebaseAuth.instance.currentUser;
    final item = _items[index];

    if (item.quantity > 1) {
      if (user != null) {
        await _firestoreService.updateCartQuantity(user.uid, item.product.id, item.quantity - 1);
      } else {
        _items[index].quantity--;
        notifyListeners();
      }
    }
  }

  Future<void> removeAt(int index) async {
    if (index < 0 || index >= _items.length) return;

    final user = FirebaseAuth.instance.currentUser;
    final item = _items[index];

    if (user != null) {
      await _firestoreService.removeFromCart(user.uid, item.product.id);
    } else {
      _items.removeAt(index);
      notifyListeners();
    }
  }

  Future<void> clearCart() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _firestoreService.clearCart(user.uid);
      // _syncWithFirestore listener will update the local list
    } else {
      _items.clear();
      notifyListeners();
    }
  }
}
