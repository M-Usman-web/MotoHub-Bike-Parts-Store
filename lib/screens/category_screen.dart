import 'package:flutter/material.dart';
import '../widgets/desktop_header.dart';
import '../widgets/mobile_header.dart';
import '../widgets/product_grid.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/sidebar.dart';
import '../theme/colors.dart';
import '../widgets/cart_drawer.dart';

class CategoryScreen extends StatelessWidget {
  final String categoryName;

  CategoryScreen({super.key, required this.categoryName});

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isDesktop = constraints.maxWidth > 800;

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
          _buildCategoryHero(),
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 1200),
                child: ProductGrid(
                  isDesktop: true,
                  selectedCategory: categoryName,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      child: Column(
        children: [
          MobileHeader(),
          _buildCategoryHero(),
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 10),
            child: ProductGrid(
              isDesktop: false,
              selectedCategory: categoryName,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCategoryHero() {
    return Container(
      width: double.infinity,
      height: 150,
      color: AppColors.darkBackground,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            categoryName.isEmpty ? 'ALL PRODUCTS' : categoryName.toUpperCase(),
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Home', style: TextStyle(color: Colors.white)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Icon(Icons.chevron_right, color: Colors.white, size: 16),
              ),
              Text(categoryName.isEmpty ? 'All Products' : categoryName, style: TextStyle(color: AppColors.primaryRed)),
            ],
          )
        ],
      ),
    );
  }
}
