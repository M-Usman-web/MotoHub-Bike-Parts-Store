import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/user_profile_model.dart';
import '../models/order_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ==========================================
  // USER ROLE MANAGEMENT
  // ==========================================

  /// Get user role from Firestore (ROOT LEVEL)
  Future<String> getUserRole(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        // SHART: Root level se directly 'role' fetch karo
        String role = doc.get('role') ?? 'user';
        print("✅ Fetched Role from Firestore: '$role' for UID: $uid"); // Debug
        return role;
      }
      print("⚠️ User document not found for UID: $uid");
      return 'user';
    } catch (e) {
      print('❌ Error fetching user role: $e');
      return 'user';
    }
  }

  /// Create user profile in Firestore after signup
  Future<void> createUserProfile(String uid, String name, String email) async {
    try {
      await _db.collection('users').doc(uid).set({
        'fullName': name,
        'email': email,
        'phoneNumber': '',
        'addressList': [],
        'role': 'user', // Default role
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Error creating user profile: $e');
      rethrow;
    }
  }

  /// Update user role (admin only)
  Future<void> setUserRole(String uid, String role) async {
    try {
      await _db.collection('users').doc(uid).update({'role': role});
    } catch (e) {
      print('❌ Error updating user role: $e');
      rethrow;
    }
  }

  // ==========================================
  // USER PROFILE CRUD ('users' collection)
  // ==========================================

  Future<void> saveUserProfile(UserProfileModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap(), SetOptions(merge: true));
  }

  Future<void> addAddress(String uid, String newAddress) async {
    await _db.collection('users').doc(uid).collection('addresses').add({
      'address': newAddress,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Future<void> addAddressMap(String uid, Map<String, dynamic> addressData) async {
    try {
      print('🔹 FirestoreService.addAddressMap called with UID: $uid');
      print('🔹 Address data: $addressData');
      
      final docRef = await _db.collection('users').doc(uid).collection('addresses').add(addressData);
      
      print('✅ Address added with ID: ${docRef.id}');
    } catch (e) {
      print('❌ FirestoreService Error: $e');
      rethrow;
    }
  }

  Stream<QuerySnapshot> getAddressesStream(String uid) {
    return _db.collection('users').doc(uid).collection('addresses').orderBy('createdAt', descending: true).snapshots();
  }

  // ==========================================
  // PRODUCT CRUD ('products' collection)
  // ==========================================

  /// Add new product
  Future<void> addProduct(ProductModel product) async {
    try {
      await _db.collection('products').add(product.toMap());
      print('✅ Product added successfully');
    } catch (e) {
      print('❌ Error adding product: $e');
      rethrow;
    }
  }

  /// Update existing product
  Future<void> updateProduct(String productId, Map<String, dynamic> data) async {
    try {
      await _db.collection('products').doc(productId).update(data);
      print('✅ Product updated successfully');
    } catch (e) {
      print('❌ Error updating product: $e');
      rethrow;
    }
  }

  /// Delete product
  Future<void> deleteProduct(String productId) async {
    try {
      await _db.collection('products').doc(productId).delete();
      print('✅ Product deleted successfully');
    } catch (e) {
      print('❌ Error deleting product: $e');
      rethrow;
    }
  }

  /// Get single product
  Future<ProductModel?> getProduct(String productId) async {
    try {
      final doc = await _db.collection('products').doc(productId).get();
      if (doc.exists) {
        return ProductModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      print('❌ Error fetching product: $e');
      return null;
    }
  }

  /// Get products by category
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      final snapshot = await _db.collection('products')
          .where('category', isEqualTo: category)
          .get();
      return snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('❌ Error fetching products by category: $e');
      return [];
    }
  }

  // ==========================================
  // PRODUCT STREAMS (Real-time Updates)
  // ==========================================

  Stream<List<ProductModel>> getProductsStream() {
    return _db.collection('products').orderBy('createdAt', descending: true).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => ProductModel.fromMap(doc.data(), doc.id)).toList());
  }

  Stream<List<ProductModel>> getProductsByCategoryStream(String category) {
    return _db.collection('products')
        .where('category', isEqualTo: category)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ProductModel.fromMap(doc.data(), doc.id)).toList());
  }

  // ==========================================
  // ORDER CRUD ('orders' collection)
  // ==========================================

  /// Place an order (User action)
  Future<String> placeOrder(OrderModel order) async {
    try {
      final docRef = await _db.collection('orders').add(order.toMap());
      print('✅ Order placed successfully: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Error placing order: $e');
      rethrow;
    }
  }

  /// Update order status (Admin action)
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _db.collection('orders').doc(orderId).update({'status': newStatus});
      print('✅ Order status updated to: $newStatus');
    } catch (e) {
      print('❌ Error updating order status: $e');
      rethrow;
    }
  }

  /// Get single order
  Future<OrderModel?> getOrder(String orderId) async {
    try {
      final doc = await _db.collection('orders').doc(orderId).get();
      if (doc.exists) {
        return OrderModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      print('❌ Error fetching order: $e');
      return null;
    }
  }

  /// Delete order
  Future<void> deleteOrder(String orderId) async {
    try {
      await _db.collection('orders').doc(orderId).delete();
      print('✅ Order deleted successfully');
    } catch (e) {
      print('❌ Error deleting order: $e');
      rethrow;
    }
  }

  // ==========================================
  // ORDER STREAMS (Real-time Updates)
  // ==========================================

  /// Get all orders (Admin view)
  Stream<List<OrderModel>> getAllOrdersStream() {
    return _db.collection('orders').orderBy('createdAt', descending: true).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => OrderModel.fromMap(doc.data(), doc.id)).toList());
  }

  /// Get user's orders (Customer view)
  Stream<List<OrderModel>> getUserOrdersStream(String userId) {
    return _db.collection('orders')
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((snapshot) =>
        snapshot.docs.map((doc) => OrderModel.fromMap(doc.data(), doc.id)).toList());
  }

  /// Clear all items in a user's cart
  Future<void> clearCart(String uid) async {
    try {
      final cartCollection = _db.collection('users').doc(uid).collection('cart');
      final snapshot = await cartCollection.get();
      for (var doc in snapshot.docs) {
        await cartCollection.doc(doc.id).delete();
      }
      print('✅ Cleared cart for user: $uid');
    } catch (e) {
      print('❌ Error clearing cart for $uid: $e');
      rethrow;
    }
  }

  // ==========================================
  // DASHBOARD STATS (Admin)
  // ==========================================

  /// Get total product count
  Future<int> getTotalProductsCount() async {
    try {
      final snapshot = await _db.collection('products').get();
      print("✅ Product count: ${snapshot.docs.length}");
      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error fetching product count: $e');
      return 0;
    }
  }

  /// Get total orders count
  Future<int> getTotalOrdersCount() async {
    try {
      final snapshot = await _db.collection('orders').get();
      print("✅ Orders count: ${snapshot.docs.length}");
      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error fetching orders count: $e');
      return 0;
    }
  }

  /// Get total revenue
  Future<double> getTotalRevenue() async {
    try {
      final snapshot = await _db.collection('orders').get();
      double total = 0;
      for (var doc in snapshot.docs) {
        total += (doc['totalPrice'] ?? 0).toDouble();
      }
      print("✅ Total revenue: $total");
      return total;
    } catch (e) {
      print('❌ Error calculating revenue: $e');
      return 0;
    }
  }

  // ==========================================
  // SEARCH LOGIC
  // ==========================================

  Future<List<ProductModel>> searchProducts(String query) async {
    final snapshot = await _db.collection('products')
        .where('name', isGreaterThanOrEqualTo: query)
        .where('name', isLessThanOrEqualTo: '$query\uf8ff')
        .get();

    return snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
        .toList();
  }
  // ==========================================
  // REVIEWS CRUD
  // ==========================================

  Future<void> addReview(String productId, Map<String, dynamic> reviewData) async {
    try {
      await _db.collection('products').doc(productId).collection('reviews').add(reviewData);
    } catch (e) {
      print('❌ Error adding review: $e');
      rethrow;
    }
  }

  Stream<QuerySnapshot> getReviewsStream(String productId) {
    return _db.collection('products').doc(productId).collection('reviews').orderBy('createdAt', descending: true).snapshots();
  }

  // ==========================================
  // WISHLIST CRUD
  // ==========================================

  Future<void> addToWishlist(String uid, Map<String, dynamic> productData) async {
    try {
      // Use product ID as document ID to avoid duplicates
      String productId = productData['id'];
      await _db.collection('users').doc(uid).collection('wishlist').doc(productId).set(productData);
      print('✅ Added to wishlist: $productId');
    } catch (e) {
      print('❌ Error adding to wishlist: $e');
      rethrow;
    }
  }

  Future<void> removeFromWishlist(String uid, String productId) async {
    try {
      await _db.collection('users').doc(uid).collection('wishlist').doc(productId).delete();
      print('✅ Removed from wishlist: $productId');
    } catch (e) {
      print('❌ Error removing from wishlist: $e');
      rethrow;
    }
  }

  Stream<List<Map<String, dynamic>>> getWishlistStream(String uid) {
    return _db.collection('users').doc(uid).collection('wishlist').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => doc.data()).toList());
  }

  // ==========================================
  // CART CRUD
  // ==========================================

  Future<void> addToCart(String uid, Map<String, dynamic> cartItemData) async {
    try {
      String productId = cartItemData['product']['id'];
      await _db.collection('users').doc(uid).collection('cart').doc(productId).set(cartItemData);
      print('✅ Added to cart: $productId');
    } catch (e) {
      print('❌ Error adding to cart: $e');
      rethrow;
    }
  }

  Future<void> removeFromCart(String uid, String productId) async {
    try {
      await _db.collection('users').doc(uid).collection('cart').doc(productId).delete();
      print('✅ Removed from cart: $productId');
    } catch (e) {
      print('❌ Error removing from cart: $e');
      rethrow;
    }
  }

  Future<void> updateCartQuantity(String uid, String productId, int quantity) async {
    try {
      await _db.collection('users').doc(uid).collection('cart').doc(productId).update({'quantity': quantity});
    } catch (e) {
      print('❌ Error updating cart quantity: $e');
      rethrow;
    }
  }

  Stream<List<Map<String, dynamic>>> getCartStream(String uid) {
    return _db.collection('users').doc(uid).collection('cart').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => doc.data()).toList());
  }
}
