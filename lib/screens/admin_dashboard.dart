import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/categories_data.dart';
import '../services/firestore_service.dart';

import 'home_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final FirestoreService _firestoreService = FirestoreService();
  int _selectedTab = 0;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    bool isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        toolbarHeight: 70,
        title: Row(
          children: [
            Image.asset('assets/images/logo.png', height: 50, fit: BoxFit.contain),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'MotoHub Admin',
                style: TextStyle(fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 2,
        actions: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Center(
              child: GestureDetector(
                onTap: () async {
                  await FirebaseAuth.instance.signOut();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => HomeScreen()),
                    (route) => false,
                  );
                },
                child: Text('Sign Out', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.red)),
              ),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          // Sidebar Navigation
          if (isDesktop)
            Container(
              width: 250,
              color: Colors.white,
              child: Column(
                children: [
                  _buildNavItem(0, Icons.dashboard, 'Dashboard'),
                  _buildNavItem(1, Icons.inventory, 'Inventory'),
                  _buildNavItem(2, Icons.shopping_cart, 'Orders'),
                ],
              ),
            ),
          // Main Content
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: _buildTabContent(),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: !isDesktop
          ? BottomNavigationBar(
              currentIndex: _selectedTab,
              onTap: (index) => setState(() => _selectedTab = index),
              items: [
                BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
                BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'Inventory'),
                BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Orders'),
              ],
            )
          : null,
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        color: isSelected ? Colors.red.shade50 : Colors.transparent,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.red : Colors.grey, size: 24),
            SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.red : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTab) {
      case 0:
        return _buildDashboard();
      case 1:
        return _buildInventoryTab();
      case 2:
        return _buildOrdersTab();
      default:
        return _buildDashboard();
    }
  }

  // ===== DASHBOARD TAB =====
  Widget _buildDashboard() {
    bool isDesktop = MediaQuery.of(context).size.width > 800;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Dashboard Overview', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        SizedBox(height: 30),
        isDesktop
            ? Row(
                children: [
                  Expanded(child: _buildStatCard('Total Products', Icons.inventory, Colors.blue)),
                  SizedBox(width: 20),
                  Expanded(child: _buildStatCard('Total Orders', Icons.shopping_bag, Colors.green)),
                  SizedBox(width: 20),
                  Expanded(child: _buildStatCard('Total Revenue', Icons.attach_money, Colors.orange)),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildStatCard('Total Products', Icons.inventory, Colors.blue),
                  SizedBox(height: 20),
                  _buildStatCard('Total Orders', Icons.shopping_bag, Colors.green),
                  SizedBox(height: 20),
                  _buildStatCard('Total Revenue', Icons.attach_money, Colors.orange),
                ],
              ),
      ],
    );
  }

  Widget _buildStatCard(String title, IconData icon, Color color) {
    return FutureBuilder(
      future: _getStatValue(title),
      builder: (context, snapshot) {
          Widget valueWidget;

          if (snapshot.connectionState == ConnectionState.waiting) {
            // Show spinner while loading
            valueWidget = SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(color)),
            );
          } else if (snapshot.hasError) {
            // Show error
            valueWidget = Text('Error', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.red));
            print('❌ Error loading $title: ${snapshot.error}');
          } else if (snapshot.hasData) {
            // Show data
            String value = snapshot.data?.toString() ?? '0';
            valueWidget = Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color));
          } else {
            // No data
            valueWidget = Text('0', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color));
          }

          return Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.grey)),
                    Icon(icon, color: color, size: 32),
                  ],
                ),
                SizedBox(height: 12),
                valueWidget,
              ],
            ),
          );
        },
      );
  }

  Future<dynamic> _getStatValue(String title) async {
    try {
      if (title == 'Total Products') {
        int count = await _firestoreService.getTotalProductsCount();
        return count;
      } else if (title == 'Total Orders') {
        int count = await _firestoreService.getTotalOrdersCount();
        return count;
      } else {
        double revenue = await _firestoreService.getTotalRevenue();
        return 'Rs. ${revenue.toStringAsFixed(0)}';
      }
    } catch (e) {
      print('❌ Error getting stat value for $title: $e');
      return '0';
    }
  }

  // ===== INVENTORY TAB =====
  Widget _buildInventoryTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                'Inventory Management',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(width: 10),
            ElevatedButton.icon(
              onPressed: () => _showAddProductDialog(),
              icon: Icon(Icons.add),
              label: Text('Add Product'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
          ],
        ),
        SizedBox(height: 20),
        // Search Box
        TextField(
          onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
          decoration: InputDecoration(
            hintText: 'Search products by name...',
            prefixIcon: Icon(Icons.search, color: Colors.grey),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        SizedBox(height: 20),
        StreamBuilder<List<ProductModel>>(
          stream: _firestoreService.getProductsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text('No products found'));
            }

            // Filter products based on search query
            final allProducts = snapshot.data!;
            final filteredProducts = _searchQuery.isEmpty
                ? allProducts
                : allProducts
                    .where((product) => product.name.toLowerCase().contains(_searchQuery))
                    .toList();

            if (filteredProducts.isEmpty) {
              return Center(
                child: Text('No products found for "$_searchQuery"'),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: filteredProducts.length,
              itemBuilder: (context, index) {
                final product = filteredProducts[index];
                return _buildProductCard(product);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildProductCard(ProductModel product) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // Product Image
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: product.imageUrl.isNotEmpty
                ? (product.imageUrl.startsWith('assets/')
                    ? Image.asset(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(Icons.image_not_supported, color: Colors.grey),
                      )
                    : Image.network(
                        product.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(Icons.image_not_supported, color: Colors.grey),
                      ))
                : Icon(Icons.image_not_supported, color: Colors.grey),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text('Category: ${product.category}', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text('Rs. ${product.price}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.green)),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.edit, color: Colors.blue),
                onPressed: () => _showEditProductDialog(product),
              ),
              IconButton(
                icon: Icon(Icons.delete, color: Colors.red),
                onPressed: () => _showDeleteConfirmation(product.id),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddProductDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final categoryController = TextEditingController(text: appCategories.isNotEmpty ? appCategories.first : '');
    final descriptionController = TextEditingController();
    final imageUrlController = TextEditingController();
    final stockController = TextEditingController(text: '20');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add New Product'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: 'Product Name', border: OutlineInputBorder()),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Price', border: OutlineInputBorder()),
                ),
                SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: appCategories.contains(categoryController.text) ? categoryController.text : (appCategories.isNotEmpty ? appCategories.first : null),
                  decoration: InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                  items: appCategories.map((String category) {
                    return DropdownMenuItem(value: category, child: Text(category));
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      categoryController.text = newValue;
                    }
                  },
                ),
                SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: imageUrlController,
                  decoration: InputDecoration(labelText: 'Image URL', border: OutlineInputBorder()),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: stockController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Stock Quantity', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty || priceController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('❌ Please fill all required fields'), backgroundColor: Colors.red),
                  );
                  return;
                }

                try {
                  final product = ProductModel(
                    id: '',
                    name: nameController.text,
                    price: double.parse(priceController.text),
                    category: categoryController.text,
                    description: descriptionController.text,
                    imageUrl: imageUrlController.text,
                    stock: int.tryParse(stockController.text) ?? 20,
                    createdAt: DateTime.now(),
                  );

                  await _firestoreService.addProduct(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('✅ Product added successfully'), backgroundColor: Colors.green),
                  );
                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('❌ Error: $e'), backgroundColor: Colors.red),
                  );
                }
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _showEditProductDialog(ProductModel product) {
    final nameController = TextEditingController(text: product.name);
    final priceController = TextEditingController(text: product.price.toString());
    final categoryController = TextEditingController(text: appCategories.contains(product.category) ? product.category : (appCategories.isNotEmpty ? appCategories.first : ''));
    final descriptionController = TextEditingController(text: product.description);
    final imageUrlController = TextEditingController(text: product.imageUrl);
    final stockController = TextEditingController(text: product.stock.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Edit Product'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: 'Product Name', border: OutlineInputBorder()),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Price', border: OutlineInputBorder()),
                ),
                SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: appCategories.contains(categoryController.text) ? categoryController.text : (appCategories.isNotEmpty ? appCategories.first : null),
                  decoration: InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                  items: appCategories.map((String category) {
                    return DropdownMenuItem(value: category, child: Text(category));
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      categoryController.text = newValue;
                    }
                  },
                ),
                SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: imageUrlController,
                  decoration: InputDecoration(labelText: 'Image URL', border: OutlineInputBorder()),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: stockController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Stock Quantity', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                try {
                  await _firestoreService.updateProduct(product.id, {
                    'name': nameController.text,
                    'price': double.parse(priceController.text),
                    'category': categoryController.text,
                    'description': descriptionController.text,
                    'imageUrl': imageUrlController.text,
                    'stock': int.tryParse(stockController.text) ?? 20,
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('✅ Product updated successfully'), backgroundColor: Colors.green),
                  );
                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('❌ Error: $e'), backgroundColor: Colors.red),
                  );
                }
              },
              child: Text('Update'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmation(String productId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Delete Product'),
          content: Text('Are you sure you want to delete this product?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
            ElevatedButton(
              onPressed: () async {
                try {
                  await _firestoreService.deleteProduct(productId);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('✅ Product deleted successfully'), backgroundColor: Colors.green),
                  );
                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('❌ Error: $e'), backgroundColor: Colors.red),
                  );
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  // ===== ORDERS TAB =====
  Widget _buildOrdersTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('All Customer Orders', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        SizedBox(height: 30),
        StreamBuilder<List<OrderModel>>(
          stream: _firestoreService.getAllOrdersStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text('No orders found'));
            }

            final orders = snapshot.data!;
            return ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];
                return _buildOrderCard(order);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          left: BorderSide(
            width: 4,
            color: order.status == 'Delivered' ? Colors.green : Colors.orange,
          ),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Order: ${order.id}', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  Text(order.userName, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: order.status == 'Delivered' ? Colors.green.shade50 : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.status,
                  style: TextStyle(
                    color: order.status == 'Delivered' ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text('Address: ${order.address}', style: TextStyle(fontSize: 13, color: Colors.grey)),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total: Rs. ${order.totalPrice}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              if (order.status == 'Pending')
                ElevatedButton.icon(
                  onPressed: () => _updateOrderStatus(order.id),
                  icon: Icon(Icons.check_circle, size: 18),
                  label: Text('Mark Delivered'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                )
              else
                Text('✅ Delivered', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }

  void _updateOrderStatus(String orderId) async {
    try {
      await _firestoreService.updateOrderStatus(orderId, 'Delivered');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ Order marked as delivered'), backgroundColor: Colors.green),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error: $e'), backgroundColor: Colors.red),
      );
    }
  }
}
