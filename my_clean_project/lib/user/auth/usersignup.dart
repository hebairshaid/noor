import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';
import 'package:matbakhi/widgets/apptext.dart';
import 'package:matbakhi/widgets/textfield.dart';

class UserSignUpScreen extends StatefulWidget {
  const UserSignUpScreen({super.key});

  @override
  State<UserSignUpScreen> createState() => _UserSignUpScreenState();
}

class _UserSignUpScreenState extends State<UserSignUpScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    usernameController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void validateAndSignUp() async {
    if (emailController.text.trim().isEmpty ||
        usernameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        passwordController.text.isEmpty ||
        confirmPasswordController.text.isEmpty) {
      _showSnackBar("Please fill all fields", Colors.red);
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      _showSnackBar("Passwords do not match", Colors.red);
      return;
    }

    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      String uid = userCredential.user!.uid;

      await FirebaseFirestore.instance.collection('users').doc(uid).set({
        'uid': uid,
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'username': usernameController.text.trim(),
        'address': '',
        'role': 'user',
        'createdAt': Timestamp.now(),
      });

      await userCredential.user!.sendEmailVerification();

      _showSnackBar(
          "Verification link sent! Please check your email.", Colors.blue);
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      _showSnackBar(e.message ?? "Registration failed", Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating),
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
            AppText(text: "Email"),
            AppTextField(
                controller: emailController, type: ValidationType.email),
            AppText(text: "User name"),
            AppTextField(
                controller: usernameController, type: ValidationType.details),
            AppText(text: "Phone Number"),
            AppTextField(
                controller: phoneController, type: ValidationType.details),
            AppText(text: "Password"),
            AppTextField(
                controller: passwordController, type: ValidationType.password),
            AppText(text: "Confirm Password"),
            AppTextField(
              controller: confirmPasswordController,
              type: ValidationType.password,
              matchController: passwordController,
            ),
            SizedBox(height: responsiveHeight(context, 50)),
            Center(
              child: OutlinedButton(
                onPressed: validateAndSignUp,
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 250, 233, 190),
                  foregroundColor: const Color.fromARGB(255, 72, 39, 14),
                  side: const BorderSide(
                      color: Color.fromARGB(255, 72, 39, 14), width: 2),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                child: const Text(
                  '             Sign up             ',
                  style: TextStyle(
                      color: Color.fromARGB(255, 72, 39, 14), fontSize: 20),
                ),
              ),
            ),
            SizedBox(height: responsiveHeight(context, 10)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppText(
                    text: "Already have an account ? ",
                    padding: EdgeInsets.zero),
                InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  child: AppText2(
                      text: "Login", padding: EdgeInsets.zero, isBold: true),
                ),
              ],
            ),
            SizedBox(height: responsiveHeight(context, 50)),
          ],
        ),
      ),
    );
  }
}
