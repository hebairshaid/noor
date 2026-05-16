import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';
import 'package:matbakhi/widgets/apptext.dart';
import 'package:matbakhi/widgets/textfield.dart';

class ChefSignUpScreen extends StatefulWidget {
  const ChefSignUpScreen({super.key});

  @override
  State<ChefSignUpScreen> createState() => _ChefSignUpScreenState();
}

class _ChefSignUpScreenState extends State<ChefSignUpScreen> {
  final TextEditingController locationController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController specialtyController = TextEditingController();
  final TextEditingController chefTitleController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    locationController.dispose();
    emailController.dispose();
    usernameController.dispose();
    phoneController.dispose();
    specialtyController.dispose();
    chefTitleController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void validateAndSignUp() async {
    if (locationController.text.isEmpty ||
        emailController.text.isEmpty ||
        usernameController.text.isEmpty ||
        phoneController.text.isEmpty ||
        specialtyController.text.isEmpty ||
        chefTitleController.text.isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      _showSnack("All fields are required", Colors.red);
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      _showSnack("Passwords do not match", Colors.red);
      return;
    }

    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      User? user = userCredential.user;

      if (user != null) {
        await user.sendEmailVerification();
        String uid = user.uid;

        await FirebaseFirestore.instance.collection('chef').doc(uid).set({
          'uid': uid,
          'location': locationController.text.trim(),
          'email': emailController.text.trim(),
          'username': usernameController.text.trim(),
          'phone': phoneController.text.trim(),
          'specialty': specialtyController.text.trim(),
          'bio': chefTitleController.text.trim(),
          'role': 'chef',
          'items': [],
          'createdAt': FieldValue.serverTimestamp(),
        });

        _showSnack("Verification link sent! Please verify within 5 minutes.",
            Colors.blue);

        await FirebaseAuth.instance.signOut();

        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.pop(context);
        });
      }
    } on FirebaseAuthException catch (e) {
      _showSnack(e.message ?? "Signup failed", Colors.red);
    } catch (e) {
      _showSnack("Error: ${e.toString()}", Colors.red);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldBackgroundColor,
        automaticallyImplyLeading: false,
        title:
            Center(child: AppText(text: "Sign Up", padding: EdgeInsets.zero)),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 70),
              child: Divider(color: AppColors.textcolor, thickness: 1.5),
            ),
            SizedBox(height: responsiveHeight(context, 20)),
            AppText(text: "User name"),
            AppTextField(
                controller: usernameController, type: ValidationType.details),
            AppText(text: "Email"),
            AppTextField(
                controller: emailController, type: ValidationType.email),
            AppText(text: "Phone Number"),
            AppTextField(
                controller: phoneController, type: ValidationType.details),
            AppText(text: "Specialty"),
            AppTextField(
                controller: specialtyController, type: ValidationType.details),
            AppText(text: "Location"),
            AppTextField(
                controller: locationController, type: ValidationType.details),
            AppText(text: "Bio"),
            AppTextField(
                controller: chefTitleController, type: ValidationType.details),
            AppText(text: "Password"),
            AppTextField(
                controller: passwordController, type: ValidationType.password),
            AppText(text: "Confirm Password"),
            AppTextField(
              controller: confirmPasswordController,
              type: ValidationType.password,
              matchController: passwordController,
            ),
            SizedBox(height: responsiveHeight(context, 40)),
            Center(
              child: OutlinedButton(
                onPressed: validateAndSignUp,
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFFAE9BE),
                  foregroundColor: const Color(0xFF48270E),
                  side: const BorderSide(color: Color(0xFF48270E), width: 2),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                ),
                child: const Text('Sign up', style: TextStyle(fontSize: 20)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
