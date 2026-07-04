import 'package:flutter/material.dart';

import '../models/wishlist.dart';
import '../theme/colors.dart';
import '../widgets/cart_drawer.dart';
import '../widgets/desktop_header.dart';
import '../widgets/mobile_header.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/sidebar.dart';
import '../widgets/product_card.dart';

class WishlistScreen extends StatelessWidget {
  WishlistScreen({super.key});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth > 800;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.lightGrey,
          drawer: MobileSidebar(),
          endDrawer: CartDrawer(),
          body: isDesktop ? _buildDesktopLayout() : _buildMobileLayout(),
          bottomNavigationBar: isDesktop ? null : MobileBottomNavBar(),
        );
      },
    );
  }

  Widget _buildDesktopLayout() {
    return SingleChildScrollView(
      child: Column(
        children: [
          DesktopHeader(),
          _buildHero(),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: _buildWishlistGrid(isDesktop: true),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      child: Column(
        children: [
          MobileHeader(),
          _buildHero(),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: _buildWishlistGrid(isDesktop: false),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      height: 150,
      color: AppColors.darkBackground,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'WISHLIST',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text('Home', style: TextStyle(color: Colors.white)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.0),
                child: Icon(Icons.chevron_right, color: Colors.white, size: 16),
              ),
              Text('Wishlist', style: TextStyle(color: Colors.red)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWishlistGrid({required bool isDesktop}) {
    return AnimatedBuilder(
      animation: WishlistController.instance,
      builder: (context, child) {
        final items = WishlistController.instance.items;

        if (items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 80.0, horizontal: 20),
            child: Column(
              children: [
                Icon(Icons.favorite_border, size: 90, color: Colors.grey.shade300),
                const SizedBox(height: 20),
                const Text(
                  'Wishlist is empty.',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  'Add products from the home page by tapping the heart icon on hover.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isDesktop ? 3 : 2,
            childAspectRatio: isDesktop ? 0.85 : 0.65,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemCount: items.length,
          itemBuilder: (context, index) {
            return ProductCard(
              product: items[index],
              isDesktop: isDesktop,
            );
          },
        );
      },
    );
  }
}
