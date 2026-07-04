import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../screens/category_screen.dart';

class MainNavigationBar extends StatelessWidget {
  final List<String> navItems = ['Home', 'About Us', 'Contact Us'];

  MainNavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.textDark,
      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
      child: Column(
        children: [
          Wrap(
            spacing: 40,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: navItems.map((item) => _buildNavItem(context, item)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, String title) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CategoryScreen(categoryName: title)),
          );
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: title == 'Home' ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
