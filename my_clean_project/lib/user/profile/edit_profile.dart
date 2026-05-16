import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/user/auth/userlogin.dart';
import 'package:matbakhi/user/profile/profiletextfield.dart';
import 'package:matbakhi/widgets/apptext.dart';

class ProfileScreen extends StatefulWidget {
  final String userName;
  final String email;
  final String phone;
  final String location;

  const ProfileScreen({
    super.key,
    required this.email,
    required this.phone,
    required this.userName,
    required this.location,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String displayUserName;
  late String displayEmail;
  late String displayPhone;
  late String displayLocation;
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    displayUserName = widget.userName;
    displayEmail = widget.email;
    displayPhone = widget.phone;
    displayLocation = widget.location;
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> updateUserData(String field, String newValue) async {
    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        field: newValue,
      });

      if (!mounted) return;

      setState(() {
        if (field == 'username') displayUserName = newValue;
        if (field == 'email') displayEmail = newValue;
        if (field == 'phone') displayPhone = newValue;
        if (field == 'address') displayLocation = newValue;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${field.toUpperCase()} updated successfully!"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Update failed: $e"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _reauthenticateAndDelete(String password) async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) return;

      AuthCredential credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);

      String uid = user.uid;
      await FirebaseFirestore.instance.collection('users').doc(uid).delete();
      await user.delete();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const UserLogin()),
        (route) => false,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text("Account permanently deleted. We hope to see you again!"),
          backgroundColor: Colors.black87,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Delete failed: Password might be incorrect or $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
        title: const AppText(text: "Profile", padding: EdgeInsets.zero),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 70),
              child: Divider(color: AppColors.brown, thickness: 1.5),
            ),
            const SizedBox(height: 20),
            ProfileTextField(
              label: "User Name",
              text: displayUserName,
              onSave: (val) => updateUserData('username', val),
            ),
            ProfileTextField(
              label: "Email",
              text: displayEmail,
              onSave: (val) => updateUserData('email', val),
            ),
            ProfileTextField(
              label: "Phone Number",
              text: displayPhone,
              onSave: (val) => updateUserData('phone', val),
            ),
            ProfileTextField(
              label: "Location",
              text: displayLocation,
              onSave: (val) => updateUserData('address', val),
            ),
            const SizedBox(height: 60),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.red.shade400,
                  side: BorderSide.none,
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () => _confirmDeletion(),
                child: const Text(
                  "Delete Account",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _confirmDeletion() {
    _passwordController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Security Verification"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                "To delete your account permanently, please enter your password:"),
            const SizedBox(height: 15),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: "Enter your password",
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 10),
            const Text("Warning: This action cannot be undone.",
                style: TextStyle(color: Colors.red, fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              if (_passwordController.text.isNotEmpty) {
                String pass = _passwordController.text;
                Navigator.pop(context);
                _reauthenticateAndDelete(pass);
              }
            },
            child: const Text("Delete Forever",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
