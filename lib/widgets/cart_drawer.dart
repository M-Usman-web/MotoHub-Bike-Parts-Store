import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../theme/colors.dart';
import '../screens/checkout_screen.dart';

class CartDrawer extends StatefulWidget {
  const CartDrawer({super.key});

  @override
  _CartDrawerState createState() => _CartDrawerState();
}

class _CartDrawerState extends State<CartDrawer> {
  bool _agreedToTerms = false;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: MediaQuery.of(context).size.width > 400 ? 400 : MediaQuery.of(context).size.width * 0.85,
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SHOPPING CART',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: AppColors.textDark),
                    onPressed: () => Navigator.of(context).pop(),
                  )
                ],
              ),
            ),
            Divider(height: 1, color: Colors.grey.shade300),
            
            // Cart Items
            Expanded(
              child: AnimatedBuilder(
                animation: CartController.instance,
                builder: (context, child) {
                  final cartItems = CartController.instance.items;

                  if (cartItems.isEmpty) {
                    return Center(
                      child: Text('Your cart is empty', style: TextStyle(color: AppColors.textGrey)),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: cartItems.length,
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return _buildCartItem(item, index);
                    },
                  );
                },
              ),
            ),
            
            // Subtotal & Actions Section
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black12, offset: Offset(0, -2), blurRadius: 4),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedBuilder(
                    animation: CartController.instance,
                    builder: (context, child) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Subtotal:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(
                            'Rs.${CartController.instance.subtotal.toStringAsFixed(2)} PKR',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Taxes and shipping calculated at checkout',
                    style: TextStyle(color: AppColors.textGrey, fontSize: 13),
                  ),
                  SizedBox(height: 15),
                  Row(
                    children: [
                      Checkbox(
                        value: _agreedToTerms,
                        onChanged: (val) {
                          setState(() {
                            _agreedToTerms = val ?? false;
                          });
                        },
                        activeColor: AppColors.primaryRed,
                      ),
                      Expanded(
                        child: Text(
                          'I agree with the terms and conditions.',
                          style: TextStyle(color: AppColors.textGrey, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 15),
                  // View Cart Button
                  SizedBox(height: 15),
                  // Checkout Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (!_agreedToTerms) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Please accept terms and conditions')),
                          );
                          return;
                        }

                        final cartItems = CartController.instance.items
                            .map((c) => {
                                  'name': c.product.title,
                                  'quantity': c.quantity,
                                  'price': c.product.currentPrice,
                                })
                            .toList();

                        final totalAmount = CartController.instance.subtotal;

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CheckoutScreen(
                              cartItems: cartItems,
                              total: totalAmount,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryRed,
                        padding: EdgeInsets.symmetric(vertical: 18),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      ),
                      child: Text('CHECK OUT', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.white)),
                    ),
                  ),
                  SizedBox(height: 20),
                  // Payment Icons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildPaymentIcon(Icons.payment), // Amazon
                      SizedBox(width: 10),
                      _buildPaymentIcon(Icons.credit_card), // Mastercard
                      SizedBox(width: 10),
                      _buildPaymentIcon(Icons.paypal), // Paypal
                      SizedBox(width: 10),
                      _buildPaymentIcon(Icons.account_balance_wallet), // Sofort
                      SizedBox(width: 10),
                      _buildPaymentIcon(Icons.money), // Visa
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildCartItem(CartItem item, int index) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.lightGrey,
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: item.product.url.isNotEmpty
                  ? (item.product.url.startsWith('assets/')
                      ? Image.asset(
                          item.product.url,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Icon(Icons.image, color: Colors.grey.shade400),
                        )
                      : Image.network(
                          item.product.url,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Icon(Icons.image, color: Colors.grey.shade400),
                        ))
                  : Icon(Icons.image, color: Colors.grey.shade400),
            ),
          ),
          SizedBox(width: 15),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.product.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                if (item.product.category.isNotEmpty) ...[
                  SizedBox(height: 4),
                  Text(item.product.category, style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                ],
                SizedBox(height: 8),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (item.product.originalPrice != null) ...[
                      Text(
                        'Rs.${item.product.originalPrice!.toStringAsFixed(2)}',
                        style: TextStyle(color: AppColors.textGrey, decoration: TextDecoration.lineThrough, fontSize: 13),
                      ),
                      SizedBox(width: 8),
                    ],
                    Text(
                      'Rs.${item.product.currentPrice.toStringAsFixed(2)}',
                      style: TextStyle(color: AppColors.primaryRed, fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
                SizedBox(height: 15),
                // Actions (Qty + Trash)
                Row(
                  children: [
                    Container(
                      height: 35,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 1.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove, size: 14),
                            onPressed: () => CartController.instance.decrementAt(index),
                            constraints: BoxConstraints(),
                            padding: EdgeInsets.symmetric(horizontal: 10),
                          ),
                          Text('${item.quantity}', style: TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: Icon(Icons.add, size: 14),
                            onPressed: () => CartController.instance.incrementAt(index),
                            constraints: BoxConstraints(),
                            padding: EdgeInsets.symmetric(horizontal: 10),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 15),
                    IconButton(
                      icon: Icon(Icons.delete_outline, size: 20, color: AppColors.textDark),
                      onPressed: () => CartController.instance.removeAt(index),
                      constraints: BoxConstraints(),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentIcon(IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Icon(icon, size: 24, color: Colors.blueGrey),
    );
  }

}
