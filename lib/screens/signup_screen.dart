import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../theme/colors.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _firstController = TextEditingController();
  final TextEditingController _lastController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscure = true;

  Future<void> signup() async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      print('✅ Auth account created: ${userCredential.user!.uid}');

      // ✅ ADD FIRESTORE PROFILE HERE
      String fullName = '${_firstController.text.trim()} ${_lastController.text.trim()}';
      print('🔄 Creating Firestore profile for: $fullName');
      
      await FirestoreService().createUserProfile(
        userCredential.user!.uid,
        fullName,
        _emailController.text.trim(),
      );

      print('✅ Firestore profile created successfully');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Account created successfully!'), backgroundColor: Colors.green),
        );
        Navigator.pushReplacementNamed(context, '/home');
      }
    } on FirebaseAuthException catch (e) {
      print('❌ Auth Error: ${e.message}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Signup failed'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      print('❌ General Error during signup: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  void dispose() {
    _firstController.dispose();
    _lastController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isDesktop = constraints.maxWidth > 800;
        return Scaffold(
          backgroundColor: AppColors.greyBackground,
          body: isDesktop ? _buildDesktop(context) : _buildMobile(context),
        );
      },
    );
  }

  Widget _buildDesktop(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 80.0, vertical: 60),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 24),
                // Logo
                Image.asset('assets/images/logo.png', height: 80, fit: BoxFit.contain),
                SizedBox(height: 24),
                Text('Create Account', style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                SizedBox(height: 16),
                Text('Join the ultimate motorcycle community and start shopping premium parts today.', style: TextStyle(color: AppColors.textGrey, fontSize: 16)),
                SizedBox(height: 36),
                _featureRow('Premium Products', 'Access exclusive motorcycle parts'),
                SizedBox(height: 12),
                _featureRow('Fast Shipping', 'Quick delivery to your doorstep'),
                SizedBox(height: 12),
                _featureRow('Expert Support', '24/7 customer assistance'),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 1,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 420),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 12,
                child: Padding(
                  padding: const EdgeInsets.all(28.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Sign Up', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                        SizedBox(height: 8),
                        Text('Fill in your details below', style: TextStyle(color: AppColors.textGrey)),
                        SizedBox(height: 18),
                        TextFormField(controller: _firstController, decoration: InputDecoration(labelText: 'First Name', hintText: 'John')),
                        SizedBox(height: 12),
                        TextFormField(controller: _lastController, decoration: InputDecoration(labelText: 'Last Name', hintText: 'Rider')),
                        SizedBox(height: 12),
                        TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(labelText: 'Email Address', hintText: 'name@gmail.com', helperText: 'Only @gmail.com allowed'),
                          keyboardType: TextInputType.emailAddress,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Please enter your email';
                            if (!v.contains('@')) return 'Email must contain @';
                            if (!v.toLowerCase().endsWith('@gmail.com')) return 'Email must be a gmail address (@gmail.com)';
                            return null;
                          },
                        ),
                        SizedBox(height: 12),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscure,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          onChanged: (v) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            hintText: '••••••••',
                            helperText: 'Your password must contain 8+ characters, 1 uppercase letter, 1 symbol, and 1 number.',
                            suffixIcon: IconButton(
                              icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Please enter a password';
                            if (v.length < 8) return 'Password must be at least 8 characters';
                            if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Include at least one uppercase letter';
                            if (!RegExp(r'[0-9]').hasMatch(v)) return 'Include at least one number';
                            if (!RegExp(r'[!@#\$%\^&*(),.?":{}|<>\[\]\\/~`_\-+=;:]').hasMatch(v)) return 'Include at least one special character';
                            return null;
                          },
                        ),
                        SizedBox(height: 12),
                        TextFormField(
                          controller: _confirmController,
                          obscureText: true,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          decoration: InputDecoration(labelText: 'Confirm Password', hintText: '••••••••'),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Please confirm your password';
                            if (v != _passwordController.text) return 'Passwords do not match';
                            return null;
                          },
                        ),
                        SizedBox(height: 20),
                        SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () {
                              if (_formKey.currentState != null && _formKey.currentState!.validate()) {
                                signup();
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please fix the errors')));
                              }
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryRed),
                            child: Text('Create Account', style: TextStyle(fontWeight: FontWeight.bold)),
                          ),
                        ),
                        SizedBox(height: 12),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
                          },
                          child: Text('Already have an account? Login', style: TextStyle(color: AppColors.textDark)),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobile(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 20),
          // Logo
          Image.asset('assets/images/logo.png', height: 60, fit: BoxFit.contain),
          SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 10,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Welcome', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                      SizedBox(height: 6),
                      Text('Create your MotoHub account', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textGrey)),
                      SizedBox(height: 18),
                      TextFormField(controller: _firstController, decoration: InputDecoration(labelText: 'First Name', hintText: 'John')),
                      SizedBox(height: 12),
                      TextFormField(controller: _lastController, decoration: InputDecoration(labelText: 'Last Name', hintText: 'Rider')),
                      SizedBox(height: 12),
                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(labelText: 'Email Address', hintText: 'name@gmail.com', helperText: 'Only @gmail.com allowed'),
                        keyboardType: TextInputType.emailAddress,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Please enter your email';
                          if (!v.contains('@')) return 'Email must contain @';
                          if (!v.toLowerCase().endsWith('@gmail.com')) return 'Email must be a gmail address (@gmail.com)';
                          return null;
                        },
                      ),
                      SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscure,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        onChanged: (v) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          hintText: '••••••••',
                          helperText: 'Your password must contain 8+ characters, 1 uppercase letter, 1 symbol, and 1 number.',
                          suffixIcon: IconButton(
                            icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Please enter a password';
                          if (v.length < 8) return 'Password must be at least 8 characters';
                          if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Include at least one uppercase letter';
                          if (!RegExp(r'[0-9]').hasMatch(v)) return 'Include at least one number';
                          if (!RegExp(r'[!@#\$%\^&*(),.?":{}|<>\[\]\\/~`_\-+=;:]').hasMatch(v)) return 'Include at least one special character';
                          return null;
                        },
                      ),
                      SizedBox(height: 18),
                      SizedBox(height: 48, child: ElevatedButton(onPressed: () {
                        if (_formKey.currentState != null && _formKey.currentState!.validate()) {
                          signup();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please fix the errors')));
                        }
                      }, style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryRed), child: Text('Sign Up'))),
                      SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () async {
                          try {
                            final cred = await AuthService().signInWithGoogle();
                            if (cred != null && mounted) {
                              Navigator.of(context).pushReplacementNamed('/home');
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Google Sign Up failed: $e')),
                              );
                            }
                          }
                        }, 
                        child: Text('Sign up with Google')
                      ),
                      SizedBox(height: 12),
                      // Login link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Already have an account? ', style: TextStyle(color: AppColors.textDark)),
                          TextButton(onPressed: () {
                            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LoginScreen()));
                          }, child: Text('Login', style: TextStyle(color: AppColors.primaryRed)))
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _featureRow(String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: Color(0xFFFFECEC), borderRadius: BorderRadius.circular(8)),
          child: Icon(Icons.check, color: AppColors.primaryRed, size: 18),
        ),
        SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text(subtitle, style: TextStyle(color: AppColors.textGrey)),
        ])
      ],
    );
  }

}
