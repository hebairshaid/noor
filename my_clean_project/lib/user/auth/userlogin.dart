import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/widgets/navigation.dart';
import 'package:matbakhi/user/auth/usersignup.dart';
import 'package:matbakhi/screens/forget_password.dart';
import 'package:matbakhi/utils/extenstion.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';
import 'package:matbakhi/widgets/apptext.dart';
import 'package:matbakhi/widgets/textfield.dart';

class UserLogin extends StatefulWidget {
  const UserLogin({super.key});

  @override
  State<UserLogin> createState() => _UserLoginState();
}

class _UserLoginState extends State<UserLogin> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void validateAndLogin() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      _showSnackBar("All fields are required", Colors.red);
      return;
    }

    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      if (!mounted) return;

      User? user = userCredential.user;

      if (user != null && !user.emailVerified) {
        DateTime creationTime = user.metadata.creationTime!;
        if (DateTime.now().difference(creationTime).inMinutes >= 5) {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .delete();
          await user.delete();

          if (!mounted) return;
          _showSnackBar("Account expired. Please sign up again.", Colors.red);
        } else {
          if (!mounted) return;
          _showSnackBar("Please verify your email first.", Colors.orange);
        }
        await FirebaseAuth.instance.signOut();
        return;
      }

      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .get();

      if (!mounted) return;

      if (userDoc.exists) {
        final userData = userDoc.data() as Map<String, dynamic>;

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => Navigation(
              userName: userData['username'] ?? "User",
              userEmail: userData['email'] ?? "",
              userPhone: userData['phone'] ?? "",
             location: userData['location'] ?? "",
            ),
          ),
          (route) => false,
        );
      } else {
        await FirebaseAuth.instance.signOut();
        if (!mounted) return;
        _showSnackBar("User record not found.", Colors.red);
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      print("erpppppr${e.code}");
      _showSnackBar(
          "Email or Password is incorrect" , Colors.red);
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
      backgroundColor: const Color.fromARGB(255, 255, 246, 219),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: responsiveHeight(context, 60)),
            Center(
              child: Image.asset(
                'assets/images/chat image.png',
                width: 300,
                height: 300,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 60),
              child: AppText(text: 'Email', padding: EdgeInsets.zero),
            ),
            SizedBox(height: responsiveHeight(context, 10)),
            AppTextField(
              type: ValidationType.email,
              controller: emailController,
              shouldValidate: false,
            ),
            SizedBox(height: responsiveHeight(context, 10)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 60),
              child: AppText(text: 'Password', padding: EdgeInsets.zero),
            ),
            SizedBox(height: responsiveHeight(context, 10)),
            AppTextField(
              type: ValidationType.password,
              controller: passwordController,
              shouldValidate: false,
            ),
            SizedBox(height: responsiveHeight(context, 10)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppText(
                    text: "Don't have an account?", padding: EdgeInsets.all(0)),
                InkWell(
                  onTap: () => context.push(UserSignUpScreen()),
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
            SizedBox(
              height: responsiveHeight(context, 50),
            ),
            Center(
              child: OutlinedButton(
                onPressed: validateAndLogin,
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 250, 233, 190),
                  foregroundColor: const Color.fromARGB(255, 72, 39, 14),
                  side: const BorderSide(
                      color: Color.fromARGB(255, 72, 39, 14), width: 2),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                ),
                child: const Text(
                  '             Login             ',
                  style: TextStyle(
                      color: Color.fromARGB(255, 72, 39, 14), fontSize: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
