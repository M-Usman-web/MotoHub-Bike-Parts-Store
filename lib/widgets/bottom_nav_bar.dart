import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cart.dart';
import '../models/wishlist.dart';
import '../theme/colors.dart';
import '../screens/wishlist_screen.dart';
import '../screens/category_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/login_screen.dart';
import '../screens/search_screen.dart';

class MobileBottomNavBar extends StatelessWidget {
  const MobileBottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -5),
          )
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavItem(
                Icons.grid_view_outlined, 
                'Shop', 
                false,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CategoryScreen(categoryName: '')),
                  );
                },
              ),
              AnimatedBuilder(
                animation: WishlistController.instance,
                builder: (context, child) {
                  return _buildNavItemWithBadge(
                    Icons.favorite_outline,
                    'Wishlist',
                    WishlistController.instance.totalItems.toString(),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => WishlistScreen()),
                      );
                    },
                  );
                },
              ),
              AnimatedBuilder(
                animation: CartController.instance,
                builder: (context, child) {
                  return _buildNavItemWithBadge(
                    Icons.shopping_cart_outlined,
                    'Cart',
                    CartController.instance.totalItems.toString(),
                    onTap: () {
                      Scaffold.of(context).openEndDrawer();
                    },
                  );
                },
              ),
              _buildNavItem(
                Icons.person_outline, 
                'Account', 
                false,
                onTap: () {
                  if (FirebaseAuth.instance.currentUser != null) {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => ProfileScreen()));
                  } else {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => LoginScreen()));
                  }
                },
              ),
              _buildNavItem(
                Icons.search, 
                'Search', 
                false,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SearchScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.textDark, size: 24),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 10,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItemWithBadge(IconData icon, String label, String count, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon, color: AppColors.textDark, size: 24),
              Positioned(
                right: -8,
                top: -4,
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.textDark,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    count,
                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              )
            ],
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: AppColors.textDark,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
