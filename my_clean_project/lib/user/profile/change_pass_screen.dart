import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/widgets/apptext.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isLoading = false;

  // Visibility states for each field
  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  Future<void> _changePassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      User? user = FirebaseAuth.instance.currentUser;
      String email = user!.email!;

      // 1. Re-authenticate the user
      AuthCredential credential = EmailAuthProvider.credential(
        email: email,
        password: _oldPasswordController.text.trim(),
      );

      await user.reauthenticateWithCredential(credential);

      // 2. Update password in Firebase Auth
      await user.updatePassword(_newPasswordController.text.trim());

      // 3. Update password in Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({'password': _newPasswordController.text.trim()});

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Password changed successfully!"),
            backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      String message = "Incorrect password";
      if (e.code == 'wrong-password') {
        message = "The old password is incorrect.";
      } else if (e.code == 'weak-password') {
        message = "The new password is too weak.";
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chefBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.chefBackgroundColor,
        elevation: 0,
        centerTitle: true,
        title: const AppText(text: "Change Password", padding: EdgeInsets.zero),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.brown),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Old Password Field
              _buildPasswordField(
                label: "Old Password",
                controller: _oldPasswordController,
                isObscured: _obscureOld,
                onToggle: () => setState(() => _obscureOld = !_obscureOld),
              ),

              const SizedBox(height: 20),

              // New Password Field
              _buildPasswordField(
                label: "New Password",
                controller: _newPasswordController,
                isObscured: _obscureNew,
                onToggle: () => setState(() => _obscureNew = !_obscureNew),
              ),

              const SizedBox(height: 20),

              // Confirm Password Field
              _buildPasswordField(
                label: "Confirm New Password",
                controller: _confirmPasswordController,
                isConfirm: true,
                isObscured: _obscureConfirm,
                onToggle: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),

              const SizedBox(height: 50),

              _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 140, 177, 142),
                        minimumSize: const Size(double.infinity, 55),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                      ),
                      onPressed: _changePassword,
                      child: const Text("Change Password",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPasswordField(
      {required String label,
      required TextEditingController controller,
      required bool isObscured,
      required VoidCallback onToggle,
      bool isConfirm = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
            text: label, padding: const EdgeInsets.only(left: 10, bottom: 8)),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))
            ],
          ),
          child: TextFormField(
            controller: controller,
            obscureText: isObscured,
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              border: InputBorder.none,
              suffixIcon: IconButton(
                icon: Icon(
                  isObscured
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.brown.withOpacity(0.6),
                ),
                onPressed: onToggle,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return "Field required";
              if (isConfirm && value != _newPasswordController.text)
                return "Passwords do not match";
              if (!isConfirm && value.length < 6)
                return "Must be at least 6 characters";
              return null;
            },
          ),
        ),
      ],
    );
  }
}
