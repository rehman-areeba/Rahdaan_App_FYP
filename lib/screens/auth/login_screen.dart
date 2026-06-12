import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../provider/role_selection_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/login';

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (!mounted) return;

      Navigator.pushReplacementNamed(
        context,
        RoleSelectionScreen.routeName,
      );
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() {
          _error = e.message;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'An unexpected error occurred';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    // 🔥 APP THEME COLORS
    final primary = Theme.of(context).colorScheme.primary;
    final gold = Theme.of(context).colorScheme.secondary;
    final background = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(

      // 🔥 SAME APP BACKGROUND
      backgroundColor: background,

      body: SafeArea(
        child: SingleChildScrollView(

          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              const SizedBox(height: 20),

              // 🔥 SIMPLE THEME CONTAINER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 28,
                  horizontal: 20,
                ),

                decoration: BoxDecoration(

                  // 🔥 APP THEME COLORS
                  gradient: LinearGradient(
                    colors: [
                      primary,
                      gold,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),

                  borderRadius: BorderRadius.circular(28),
                ),

                child: Column(
                  children: [

                    // 🔥 LOGO
                    Image.asset(
                      'assets/images/logo.png',
                      height: 58,
                    ),

                    const SizedBox(height: 18),

                    // 🔥 TEXT
                    const Text(
                      'Premium tailoring services for men & women',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              // 🔥 LOGIN TITLE
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Welcome Back',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: primary,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Login to continue your Raahdan journey',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 15,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // 🔥 LOGIN FORM
              Form(
                key: _formKey,

                child: Column(
                  children: [

                    // 🔥 EMAIL
                    TextFormField(
                      controller: _emailController,

                      decoration: InputDecoration(
                        labelText: 'Email',

                        prefixIcon: Icon(
                          Icons.email_outlined,
                          color: primary,
                        ),
                      ),

                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    // 🔥 PASSWORD
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,

                      decoration: InputDecoration(
                        labelText: 'Password',

                        prefixIcon: Icon(
                          Icons.lock_outline,
                          color: primary,
                        ),
                      ),

                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),

              // 🔥 ERROR
              if (_error != null) ...[
                const SizedBox(height: 14),

                Text(
                  _error!,
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],

              const SizedBox(height: 30),

              // 🔥 LOGIN BUTTON
              SizedBox(
                width: double.infinity,

                child: ElevatedButton(

                  style: ElevatedButton.styleFrom(

                    // 🔥 APP THEME BUTTON
                    backgroundColor: primary,

                    padding: const EdgeInsets.symmetric(
                      vertical: 16,
                    ),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),

                  onPressed: _loading ? null : _login,

                  child: _loading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'Login',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 22),

              // 🔥 SIGNUP
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Text(
                    'New to Raahdan? ',
                    style: TextStyle(
                      color: Colors.grey.shade700,
                    ),
                  ),

                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacementNamed(
                        context,
                        SignupScreen.routeName,
                      );
                    },

                    child: Text(
                      'Create Account',
                      style: TextStyle(
                        color: gold,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}