import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChangePasswordScreen extends StatefulWidget {
  static const routeName = '/change-password';

  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState
    extends State<ChangePasswordScreen> {

  final _formKey = GlobalKey<FormState>();

  final currentPasswordController =
      TextEditingController();

  final newPasswordController =
      TextEditingController();

  final confirmPasswordController =
      TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    currentPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> changePassword() async {

    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    try {

      setState(() => isLoading = true);

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPasswordController.text.trim(),
      );

      // 🔥 RE-AUTHENTICATE
      await user.reauthenticateWithCredential(
        credential,
      );

      // 🔥 UPDATE PASSWORD
      await user.updatePassword(
        newPasswordController.text.trim(),
      );

      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Password Changed Successfully",
          ),
        ),
      );

      Navigator.pop(context);

    } on FirebaseAuthException catch (e) {

      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.message ?? "Something went wrong",
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    final primary =
        Theme.of(context).colorScheme.primary;

    final gold =
        Theme.of(context).colorScheme.secondary;

    return Scaffold(

      appBar: AppBar(
        title: const Text("Change Password"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            children: [

              // 🔥 HEADER
              Container(
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primary, gold],
                  ),

                  borderRadius:
                      BorderRadius.circular(22),
                ),

                child: const Icon(
                  Icons.lock_reset,
                  color: Colors.white,
                  size: 45,
                ),
              ),

              const SizedBox(height: 30),

              // 🔥 CURRENT PASSWORD
              TextFormField(
                controller:
                    currentPasswordController,

                obscureText: true,

                decoration: const InputDecoration(
                  labelText: "Current Password",
                  prefixIcon: Icon(Icons.lock),
                ),

                validator: (value) {
                  if (value == null ||
                      value.isEmpty) {
                    return "Enter current password";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              // 🔥 NEW PASSWORD
              TextFormField(
                controller: newPasswordController,

                obscureText: true,

                decoration: const InputDecoration(
                  labelText: "New Password",
                  prefixIcon: Icon(Icons.lock_outline),
                ),

                validator: (value) {
                  if (value == null ||
                      value.length < 6) {
                    return "Password must be at least 6 characters";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 18),

              // 🔥 CONFIRM PASSWORD
              TextFormField(
                controller:
                    confirmPasswordController,

                obscureText: true,

                decoration: const InputDecoration(
                  labelText: "Confirm Password",
                  prefixIcon:
                      Icon(Icons.verified_user),
                ),

                validator: (value) {

                  if (value !=
                      newPasswordController.text) {
                    return "Passwords do not match";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 30),

              // 🔥 BUTTON
              SizedBox(
                width: double.infinity,

                child: ElevatedButton(
                  onPressed:
                      isLoading ? null : changePassword,

                  child: isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          "Update Password",
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}