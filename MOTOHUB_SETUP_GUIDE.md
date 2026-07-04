# MotoHub - Role-Based Access System Setup Guide

## ✅ Complete Implementation

This guide covers the complete Role-Based Access System with Full CRUD Operations for MotoHub.

---

## 📁 File Structure

```
lib/
├── models/
│   ├── product_model.dart          ✅ (Updated with createdAt)
│   ├── order_model.dart            ✅ (Updated with full structure)
│   └── user_profile_model.dart     ✅ (Updated with role field)
├── services/
│   └── firestore_service.dart      ✅ (Complete CRUD + Role Management)
├── screens/
│   ├── main.dart                   ✅ (Role-based routing)
│   ├── admin_dashboard.dart        ✅ (Admin UI - Complete)
│   ├── orders_screen.dart          ✅ (User Orders - Complete)
│   ├── home_screen.dart            (User home - already exists)
│   └── login_screen.dart           (Existing)
└── ...
```

---

## 🔐 Role-Based Navigation Flow

### Authentication → Role Check → Navigation
```
User Logs In (Firebase Auth)
        ↓
AuthWrapper fetches role from Firestore
        ↓
   role == 'admin'? 
   ├─→ YES → AdminDashboard
   └─→ NO  → HomeScreen (User)
```

---

## 📊 FirestoreService - Complete API

### User Role Management
```dart
// Get user's role
String role = await firestoreService.getUserRole(uid);

// Create user profile after signup
await firestoreService.createUserProfile(uid, name, email);

// Set user role (Admin only)
await firestoreService.setUserRole(uid, 'admin');
```

### Product CRUD
```dart
// Create
await firestoreService.addProduct(productModel);

// Read
ProductModel? product = await firestoreService.getProduct(productId);
List<ProductModel> products = await firestoreService.getProductsByCategory(category);

// Update
await firestoreService.updateProduct(productId, {'name': 'New Name', 'price': 5000});

// Delete
await firestoreService.deleteProduct(productId);

// Streams (Real-time)
firestoreService.getProductsStream();
firestoreService.getProductsByCategoryStream(category);
```

### Order CRUD
```dart
// Create (User places order)
await firestoreService.placeOrder(orderModel);

// Read
OrderModel? order = await firestoreService.getOrder(orderId);

// Update (Admin changes status)
await firestoreService.updateOrderStatus(orderId, 'Delivered');

// Delete
await firestoreService.deleteOrder(orderId);

// Streams
firestoreService.getAllOrdersStream();      // Admin view
firestoreService.getUserOrdersStream(uid);  // User view
```

### Dashboard Stats (Admin)
```dart
int productCount = await firestoreService.getTotalProductsCount();
int orderCount = await firestoreService.getTotalOrdersCount();
double revenue = await firestoreService.getTotalRevenue();
```

---

## 🎨 Admin Dashboard Features

### Tab 1: Dashboard Overview
- Total Products Count
- Total Orders Count
- Total Revenue (Rs.)

### Tab 2: Inventory Management
- ✅ View all products with real-time updates
- ✅ Add new product (form with validation)
- ✅ Edit product details
- ✅ Delete product (with confirmation)
- ✅ Product image preview

### Tab 3: Orders Management
- ✅ View all customer orders
- ✅ See order status (Pending/Delivered)
- ✅ Change order status to "Delivered"
- ✅ View customer details and address
- ✅ View order items list

---

## 👤 User Orders Screen Features

- ✅ View personal orders only
- ✅ Track order status in real-time
- ✅ Expandable order cards with details
- ✅ See individual items in each order
- ✅ Live status messages
- ✅ Empty state message when no orders

---

## 🚀 How to Use

### 1. Setup Firebase Firestore Collections

Create these collections in Firestore:
- `users` - User profiles with role field
- `products` - Product inventory
- `orders` - Customer orders

### 2. User Registration (in login_screen.dart)

```dart
// After Firebase Auth signup
await FirestoreService().createUserProfile(
  uid,
  displayName,
  email,
);
// This automatically sets role as 'user'
```

### 3. Make Someone an Admin

In Firebase Console or programmatically:
```dart
await FirestoreService().setUserRole('user_uid', 'admin');
```

### 4. Place an Order (User)

```dart
final order = OrderModel(
  id: '',
  userId: currentUser.uid,
  userName: currentUser.displayName,
  address: userAddress,
  items: [
    {'name': 'Brake Pads', 'price': 2000, 'quantity': 2},
  ],
  totalPrice: 4000,
  status: 'Pending',
  createdAt: DateTime.now(),
);

await FirestoreService().placeOrder(order);
```

### 5. Update Order Status (Admin)

```dart
await FirestoreService().updateOrderStatus(orderId, 'Delivered');
```

---

## 📱 Navigation Links

### Add to home_screen.dart or user menu:
```dart
// Navigate to Orders
Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => OrdersScreen()),
);
```

### For Admin (already in main.dart - automatic):
Admin users automatically see AdminDashboard instead of HomeScreen.

---

## ✨ Key Features

✅ No Hardcoded Credentials
✅ Real-time StreamBuilder updates
✅ Professional UI with error handling
✅ Loading indicators
✅ SnackBar notifications
✅ Form validation
✅ Delete confirmations
✅ Role-based routing
✅ Responsive design (Desktop + Mobile)
✅ Modular and clean code
✅ Production-ready

---

## 🔍 Testing

### Test Admin Flow:
1. Create user with Firebase Auth
2. In Firebase Console, set their role to 'admin'
3. Login - should see AdminDashboard

### Test User Flow:
1. Create user with Firebase Auth (role auto-sets to 'user')
2. Login - should see HomeScreen

### Test Orders:
1. User creates order via placeOrder()
2. Admin sees it in Orders tab
3. Admin marks as "Delivered"
4. User sees status update in OrdersScreen in real-time

---

## 📦 Models Summary

### ProductModel
- id, name, price, description, category, imageUrl, createdAt

### OrderModel
- id, userId, userName, address, items[], totalPrice, status, createdAt

### UserProfileModel
- uid, fullName, email, phoneNumber, addressList[], role

---

## ✅ Status

✅ Data Models - COMPLETE
✅ FirestoreService - COMPLETE
✅ Role-Based Navigation - COMPLETE
✅ Admin Dashboard - COMPLETE
✅ User Orders Screen - COMPLETE
✅ No Hardcoded Credentials - COMPLETE
✅ Error Handling - COMPLETE
✅ Loading Indicators - COMPLETE
✅ SnackBar Feedback - COMPLETE

**Ready for Play Store Deployment!** 🚀
