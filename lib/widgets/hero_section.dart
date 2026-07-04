import 'package:flutter/material.dart';
import 'dart:async';

class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  _HeroSectionState createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> {
  final List<String> images = [
    'assets/images/home.png',
    'assets/images/home2.png',
  ];
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % images.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white, // Base color if image fails
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Invisible scaffolding image that forces exactly constant container dimensions based on the FIRST image
          Opacity(
            opacity: 0.0,
            child: Image.asset(
              images[0], // Uses home.png to determine the permanent size
              width: double.infinity,
              fit: BoxFit.fitWidth,
            ),
          ),
          // Background Slideshow overlaying exactly the scaffolding bounds
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: Duration(seconds: 1),
              child: Image.asset(
                images[_currentIndex],
                key: ValueKey<int>(_currentIndex),
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover, // Keeps ratio without leaving empty space
              ),
            ),
          ),
          // Dark Overlay overlaying strictly over the image
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.5),
            ),
          ),
          // Centered Text Content
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Deluxe Parts',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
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
                  Text('Deluxe Parts', style: TextStyle(color: Colors.white)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
