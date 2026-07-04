import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/wishlist.dart';
import '../theme/colors.dart';
import '../screens/home_screen.dart';
import '../screens/wishlist_screen.dart';
import '../screens/login_screen.dart';
import '../screens/profile_screen.dart';

import '../screens/search_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DesktopHeader extends StatefulWidget {
  const DesktopHeader({super.key});

  @override
  _DesktopHeaderState createState() => _DesktopHeaderState();
}

class _DesktopHeaderState extends State<DesktopHeader> {
  final TextEditingController _searchController = TextEditingController();

  void _handleSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => SearchScreen(initialQuery: query)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 20.0),
      child: Row(
        children: [
          // Desktop Hamburger and Logo
          Container(
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.menu, color: AppColors.textDark, size: 28),
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                ),
                SizedBox(width: 10),
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (context) => HomeScreen()),
                        (route) => false,
                      );
                    },
                    child: Image.asset('assets/images/logo.png', height: 140, fit: BoxFit.contain),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 40),
          
          // Search Bar
          Expanded(
            child: Container(
              height: 45,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.borderGrey),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: TextField(
                        controller: _searchController,
                        onSubmitted: (_) => _handleSearch(),
                        decoration: InputDecoration(
                          hintText: 'Search for products',
                          hintStyle: TextStyle(color: AppColors.textGrey, fontSize: 14),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: _handleSearch,
                    child: Container(
                      height: 45,
                      padding: EdgeInsets.symmetric(horizontal: 30),
                      decoration: BoxDecoration(
                        color: AppColors.primaryRed,
                        borderRadius: BorderRadius.circular(25),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'search',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 40),
          
          // Icons
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.person_outline, color: AppColors.textDark),
                onPressed: () {
                  if (FirebaseAuth.instance.currentUser != null) {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => ProfileScreen()));
                  } else {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => LoginScreen()));
                  }
                },
              ),
              SizedBox(width: 15),
              AnimatedBuilder(
                animation: WishlistController.instance,
                builder: (context, child) {
                  return _buildIconWithBadge(
                    Icons.favorite_outline,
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
              SizedBox(width: 15),
              AnimatedBuilder(
                animation: CartController.instance,
                builder: (context, child) {
                  return _buildIconWithBadge(
                    Icons.shopping_cart_outlined,
                    CartController.instance.totalItems.toString(),
                    onTap: () {
                      Scaffold.of(context).openEndDrawer();
                    },
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconWithBadge(IconData icon, String count, {VoidCallback? onTap}) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: Icon(icon, color: AppColors.textDark),
          onPressed: onTap ?? () {},
        ),
        Positioned(
          right: 0,
          top: 0,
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
    );
  }
}
