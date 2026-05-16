import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/chef/auth/chefsignup.dart';
import 'package:matbakhi/chef/chef_nav.dart';
import 'package:matbakhi/screens/forget_password.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';
import 'package:matbakhi/widgets/apptext.dart';
import 'package:matbakhi/widgets/textfield.dart';

class ChefLogin extends StatefulWidget {
  const ChefLogin({super.key});

  @override
  State<ChefLogin> createState() => _ChefLoginState();
}

class _ChefLoginState extends State<ChefLogin> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  void validateAndLogin() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      _showSnackBar("All fields are required", Colors.red);
      return;
    }

    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      User? user = userCredential.user;

      if (user != null && !user.emailVerified) {
        DateTime creationTime = user.metadata.creationTime!;
        if (DateTime.now().difference(creationTime).inMinutes >= 5) {
          await FirebaseFirestore.instance
              .collection('chef')
              .doc(user.uid)
              .delete();
          await user.delete();
          _showSnackBar("Account expired. Please sign up again.", Colors.red);
        } else {
          _showSnackBar("Please verify your email first.", Colors.orange);
        }
        await FirebaseAuth.instance.signOut();
        return;
      }

      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('chef')
          .doc(user!.uid)
          .get();
      if (userDoc.exists) {
        final userData = userDoc.data() as Map<String, dynamic>;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => ChefNav(
              location: userData['location'],
              userName: userData['username'],
              userEmail: userData['email'],
              userPhone: userData['phone'],
            ),
          ),
          (route) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      print("eroooooooooooooooooooooooooor ${e.code}");
      _showSnackBar("Email or password is incorrect", Colors.red);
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
      backgroundColor: const Color(0xFFFFF6DB),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: responsiveHeight(context, 60)),
            Center(
                child: Image.asset('assets/images/chat image.png',
                    width: 250, height: 250)),
            AppText(text: 'Email'),
            AppTextField(
                type: ValidationType.email, controller: emailController),
            AppText(text: 'Password'),
            AppTextField(
                type: ValidationType.password, controller: passwordController),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppText(
                    text: "Don't have an account?", padding: EdgeInsets.zero),
                InkWell(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const ChefSignUpScreen())),
                  child: AppText2(
                      text: " Sign up", padding: EdgeInsets.zero, isBold: true),
                ),
              ],
            ),
            SizedBox(height: responsiveHeight(context, 10)),
            Center(
              child: InkWell(
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ForgotPasswordScreen())),
                child: AppText2(
                    text: " Forget Password ?",
                    padding: EdgeInsets.zero,
                    isBold: true),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: OutlinedButton(
                onPressed: validateAndLogin,
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFFAE9BE),
                  side: const BorderSide(color: Color(0xFF48270E), width: 2),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 80, vertical: 12),
                ),
                child: const Text('Login',
                    style: TextStyle(color: Color(0xFF48270E), fontSize: 20)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
