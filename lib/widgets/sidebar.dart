import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../models/categories_data.dart';
import '../screens/category_screen.dart';
import '../screens/home_screen.dart';

class MobileSidebar extends StatelessWidget {
  const MobileSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: AppColors.borderGrey)),
            ),
            child: Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => HomeScreen()),
                    (route) => false,
                  );
                },
                child: Image.asset('assets/images/logo.png', fit: BoxFit.contain, height: 110),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: appCategories.length,
              itemBuilder: (context, index) {
                final category = appCategories[index];
                return ListTile(
                  title: Text(
                    category.toUpperCase(),
                    style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textDark),
                  ),
                  onTap: () {
                    Navigator.pop(context); // close drawer
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CategoryScreen(categoryName: category)),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
