import 'package:flutter/material.dart';
import '../widgets/desktop_header.dart';
import '../widgets/mobile_header.dart';
import '../widgets/hero_section.dart';
import '../widgets/product_grid.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/sidebar.dart';
import '../theme/colors.dart';
import '../widgets/cart_drawer.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({super.key});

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
          HeroSection(),
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 1200),
                child: ProductGrid(isDesktop: true),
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
          HeroSection(),
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 10),
            child: ProductGrid(isDesktop: false),
          )
        ],
      ),
    );
  }
}
