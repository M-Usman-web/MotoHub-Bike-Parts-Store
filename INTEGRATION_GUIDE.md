# MotoHub - Quick Integration Examples

## 🎯 How to Integrate with Existing Code

---

## 1️⃣ Login/Signup - Create User Profile

### In your login_screen.dart or signup logic:

```dart
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';

// After Firebase Auth signup/login
Future<void> signupUser(String email, String password, String displayName) async {
  try {
    // 1. Create auth user
    UserCredential result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // 2. Update display name
    await result.user!.updateDisplayName(displayName);

    // 3. Create Firestore profile (AUTO-SETS ROLE AS 'user')
    await FirestoreService().createUserProfile(
      result.user!.uid,
      displayName,
      email,
    );

    // User profile created with role='user'
    print('✅ User created successfully');
  } catch (e) {
    print('❌ Error: $e');
  }
}
```

---

## 2️⃣ Product Grid - Use Real Firebase Data

### In your product_grid.dart:

```dart
// Already implemented! Your existing code will work
// The StreamBuilder already uses getProductsStream()

StreamBuilder<List<ProductModel>>(
  stream: _firestoreService.getProductsStream(), // ✅ Real-time updates
  builder: (context, snapshot) {
    // Products update automatically as admin adds/edits them
  },
)
```

---

## 3️⃣ Admin - Add to User Menu

### Add button to profile or menu screen:

```dart
if (userRole == 'admin') {
  ElevatedButton.icon(
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AdminDashboard()),
      );
    },
    icon: Icon(Icons.admin_panel_settings),
    label: Text('Admin Dashboard'),
    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
  );
}
```

---

## 4️⃣ Place an Order (From Cart/Checkout)

### In your checkout screen:

```dart
import '../models/order_model.dart';
import '../services/firestore_service.dart';

Future<void> checkoutOrder(List<CartItem> cartItems, String address) async {
  try {
    User? currentUser = FirebaseAuth.instance.currentUser;
    
    // 1. Calculate total
    double total = cartItems.fold(0, (sum, item) => sum + (item.price * item.quantity));

    // 2. Convert cart items to order items format
    List<Map<String, dynamic>> orderItems = cartItems.map((item) {
      return {
        'name': item.name,
        'price': item.price,
        'quantity': item.quantity,
      };
    }).toList();

    // 3. Create order
    OrderModel order = OrderModel(
      id: '', // Firestore auto-generates
      userId: currentUser!.uid,
      userName: currentUser.displayName ?? 'Customer',
      address: address,
      items: orderItems,
      totalPrice: total,
      status: 'Pending', // Always start with Pending
      createdAt: DateTime.now(),
    );

    // 4. Place order in Firestore
    await FirestoreService().placeOrder(order);

    // 5. Show success
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Order placed successfully!'),
        backgroundColor: Colors.green,
      ),
    );

    // 6. Clear cart and navigate
    // clearCart();
    // Navigator.pushReplacementNamed(context, '/orders');
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ Error placing order: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}
```

---

## 5️⃣ Add Orders Screen to Navigation

### In your profile_screen.dart or main menu:

```dart
import '../screens/orders_screen.dart';

// Add tab or button
TextButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OrdersScreen()),
    );
  },
  child: Text('My Orders'),
)
```

---

## 6️⃣ Make Someone Admin (Manually)

### Option A: Firebase Console
1. Go to Firebase Console → Firestore → users collection
2. Find user document
3. Add field: `role` = `"admin"`

### Option B: Programmatically
```dart
// Only existing admins should do this!
Future<void> makeUserAdmin(String userUid) async {
  try {
    await FirestoreService().setUserRole(userUid, 'admin');
    print('✅ User is now admin');
  } catch (e) {
    print('❌ Error: $e');
  }
}
```

---

## 7️⃣ Check User Role in Your App

```dart
import '../services/firestore_service.dart';

Future<String> checkUserRole() async {
  String uid = FirebaseAuth.instance.currentUser!.uid;
  String role = await FirestoreService().getUserRole(uid);
  
  if (role == 'admin') {
    // Show admin features
  } else {
    // Show user features
  }
  
  return role;
}
```

---

## 8️⃣ Delete Product (Admin)

```dart
Future<void> deleteProductExample(String productId) async {
  try {
    await FirestoreService().deleteProduct(productId);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Product deleted'),
        backgroundColor: Colors.green,
      ),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ Error: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}
```

---

## 9️⃣ Update Product (Admin)

```dart
Future<void> updateProductExample(String productId) async {
  try {
    await FirestoreService().updateProduct(productId, {
      'name': 'New Product Name',
      'price': 5000,
      'description': 'Updated description',
      'imageUrl': 'https://...',
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Product updated'),
        backgroundColor: Colors.green,
      ),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ Error: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}
```

---

## 🔟 Firestore Security Rules (Set in Firebase)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users can read/write their own profile
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    
    // Everyone can read products
    match /products/{productId} {
      allow read: if true;
      // Only admins can write
      allow write: if get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Everyone can read all orders
    // Users can only see their own
    match /orders/{orderId} {
      allow read: if request.auth.uid == resource.data.userId || 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
      allow create: if request.auth.uid == request.resource.data.userId;
      allow update: if get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

---

## 📝 Summary of Integration Points

| Feature | File | Method | Usage |
|---------|------|--------|-------|
| Create User | `firestore_service.dart` | `createUserProfile()` | After signup |
| Place Order | `firestore_service.dart` | `placeOrder()` | Checkout |
| Get User Orders | `firestore_service.dart` | `getUserOrdersStream()` | OrdersScreen |
| Get All Orders | `firestore_service.dart` | `getAllOrdersStream()` | AdminDashboard |
| Update Status | `firestore_service.dart` | `updateOrderStatus()` | Admin marking delivered |
| Add Product | `firestore_service.dart` | `addProduct()` | Admin form |
| Edit Product | `firestore_service.dart` | `updateProduct()` | Admin edit |
| Delete Product | `firestore_service.dart` | `deleteProduct()` | Admin delete |
| Get Role | `firestore_service.dart` | `getUserRole()` | Navigation check |

---

## ✅ Testing Checklist

- [ ] User signup creates profile with role='user'
- [ ] Admin user sees AdminDashboard on login
- [ ] Regular user sees HomeScreen on login
- [ ] Admin can add/edit/delete products
- [ ] Products appear in grid in real-time
- [ ] User can place order from cart
- [ ] Order appears in user's OrdersScreen
- [ ] Order appears in admin's Orders tab
- [ ] Admin can mark order as Delivered
- [ ] Status updates in real-time for user

**Everything is ready to use!** 🚀
