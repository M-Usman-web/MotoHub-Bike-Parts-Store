import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/checkout_screen.dart';
import 'screens/orders_screen.dart';
import 'services/firestore_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyAUsgKFv2ZeFgdTz6FVcqoeQqC4NtZ7kD8",
        authDomain: "motohub-8a1e1.firebaseapp.com",
        projectId: "motohub-8a1e1",
        storageBucket: "motohub-8a1e1.firebasestorage.app",
        messagingSenderId: "959168044595",
        appId: "1:959168044595:web:bbcead331e7f46cfec0d46",
        measurementId: "G-E8TFKE0VFN",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MotoHub',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFFFF0000)),
        useMaterial3: true,
      ),
      home: AuthWrapper(),
      routes: {
        '/login': (context) => LoginScreen(),
        '/forgot-password': (context) => ForgotPasswordScreen(),
        '/home': (context) => HomeScreen(),
        '/admin': (context) => AdminDashboard(),
        '/checkout': (context) => CheckoutScreen(cartItems: [], total: 0),
        '/orders': (context) => OrdersScreen(),
      },
    );
  }
}

/// Role-Based Navigation Wrapper
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          // User is logged in - check role
          return FutureBuilder<String>(
            future: FirestoreService().getUserRole(snapshot.data!.uid),
            builder: (context, roleSnapshot) {
              if (roleSnapshot.connectionState == ConnectionState.waiting) {
                return Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              final role = roleSnapshot.data ?? 'user';

              if (role == 'admin') {
                // Navigate to Admin Dashboard
                return AdminDashboard();
              } else {
                // Navigate to User Home
                return HomeScreen();
              }
            },
          );
        }

        // User not logged in
        return HomeScreen();
      },
    );
  }
}
