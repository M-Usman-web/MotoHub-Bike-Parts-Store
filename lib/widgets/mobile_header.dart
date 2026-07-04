import 'package:flutter/material.dart';
import '../theme/colors.dart';
import '../screens/home_screen.dart';

class MobileHeader extends StatelessWidget {
  const MobileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.menu, color: AppColors.textDark, size: 28),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => HomeScreen()),
                          (route) => false,
                        );
                      },
                      child: Image.asset('assets/images/logo.png', height: 100, fit: BoxFit.contain),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 48), // Balancing the menu icon width
            ],
          ),
          Divider(color: AppColors.borderGrey, height: 20),
        ],
      ),
    );
  }
}
