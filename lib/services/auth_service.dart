
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  // Simulate a simple database of users (in production, this would be an API)
  static final Map<String, String> _users = {
    'user@gmail.com': 'Password123!',
    'admin@gmail.com': 'AdminPass123!',
  };

  /// Authenticate user with email and password
  /// Returns true if authentication is successful, false otherwise
  static Future<bool> login(String email, String password) async {
    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 1000));

    // Check if email exists in users
    if (_users.containsKey(email)) {
      // Check if password matches
      if (_users[email] == password) {
        return true;
      }
    }
    return false;
  }

  /// Register a new user (simulated)
  static Future<bool> signup(String email, String password, String fullName) async {
    // Simulate network delay
    await Future.delayed(Duration(milliseconds: 1000));

    // Check if email already exists
    if (_users.containsKey(email)) {
      return false; // Email already registered
    }

    // Add new user
    _users[email] = password;
    return true;
  }

  /// Get currently logged-in user email (simulated)
  static String? getCurrentUser() {
    // In production, this would retrieve from secure storage
    return null;
  }

  /// Logout user
  static Future<void> logout() async {
    // Clear user session
    await Future.delayed(Duration(milliseconds: 500));
  }

  // Google Sign In (Firebase)
  Future<UserCredential?> signInWithGoogle() async {
    // Web ke liye Firebase ka apna popup best hai, is se API errors nahi aate
    if (kIsWeb) {
      GoogleAuthProvider authProvider = GoogleAuthProvider();
      // Yeh line ensure karegi ke har dafa naya account puche, auto-login na kare
      authProvider.setCustomParameters({'prompt': 'select_account'});
      return await FirebaseAuth.instance.signInWithPopup(authProvider);
    } else {
      // Mobile ke liye GoogleSignIn ka tareeqa
      final GoogleSignIn googleSignIn = GoogleSignIn(
        forceCodeForRefreshToken: true, // Har baar account select karne de
      );
      
      // Pehle logout kar taake fresh account selection ho
      await googleSignIn.signOut();
      
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) return null;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      return await FirebaseAuth.instance.signInWithCredential(credential);
    }
  }
}
