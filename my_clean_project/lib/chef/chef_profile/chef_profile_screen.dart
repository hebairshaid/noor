import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/user/auth/userlogin.dart';
import 'package:matbakhi/user/profile/profiletextfield.dart';
import 'package:matbakhi/widgets/apptext.dart';

class ChefProfileScreen extends StatefulWidget {
  final String userName;
  final String email;
  final String location;
  final String phone;
  final String speacility;
  final String? chefImage;

  const ChefProfileScreen({
    super.key,
    required this.email,
    required this.phone,
    required this.userName,
    required this.location,
    required this.speacility,
    this.chefImage,
  });

  @override
  State<ChefProfileScreen> createState() => _ChefProfileScreenState();
}

class _ChefProfileScreenState extends State<ChefProfileScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;
  final String uid = FirebaseAuth.instance.currentUser!.uid;

  Future<void> updateUserData(String field, String newValue) async {
    try {
      await FirebaseFirestore.instance.collection('chef').doc(uid).set({
        field: newValue,
      }, SetOptions(merge: true));

      _showSnackBar("updated successfully", Colors.green);
    } catch (e) {
      _showSnackBar("Failed: $e", Colors.red);
    }
  }

  Future<void> _pickAndUploadImage() async {
    final XFile? image =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (image == null) return;

    setState(() => _isUploading = true);

    try {
      String apiKey = "e6991dded305d586b36790b39116e206";
      var request = http.MultipartRequest(
          'POST', Uri.parse('https://api.imgbb.com/1/upload?key=$apiKey'));
      request.files.add(await http.MultipartFile.fromPath('image', image.path));

      var response = await request.send();
      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        var jsonResponse = json.decode(responseData);
        String imageUrl = jsonResponse['data']['url'];

        await updateUserData('chefimage', imageUrl);
      } else {
        _showSnackBar("failed to upload", Colors.red);
      }
    } catch (e) {
      _showSnackBar("connectio failed", Colors.red);
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _removeImage() async {
    await updateUserData('chefimage', "");
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(message),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _reauthenticateAndDelete(String password) async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) return;
      AuthCredential credential =
          EmailAuthProvider.credential(email: user.email!, password: password);
      await user.reauthenticateWithCredential(credential);
      await FirebaseFirestore.instance
          .collection('chef')
          .doc(user.uid)
          .delete();
      await user.delete();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const UserLogin()),
          (route) => false);
    } catch (e) {
      _showSnackBar("password in incorrect", Colors.red);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream:
          FirebaseFirestore.instance.collection('chef').doc(uid).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));

        var data = snapshot.data!.data() as Map<String, dynamic>? ?? {};

        String dbUsername = data['username'] ?? widget.userName;
        String dbSpecialty = data['specialty'] ?? widget.speacility;
        String dbEmail = data['email'] ?? widget.email;
        String dbPhone = data['phone'] ?? widget.phone;
        String dbLocation = data['location'] ?? widget.location;
        String? dbChefImage = data['chefimage'];

        return Scaffold(
          backgroundColor: AppColors.chefBackgroundColor,
          appBar: AppBar(
            backgroundColor: AppColors.chefBackgroundColor,
            elevation: 0,
            centerTitle: true,
            title: const AppText(text: "Profile", padding: EdgeInsets.zero),
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                Center(
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 15,
                                offset: const Offset(0, 8)),
                          ],
                          border: Border.all(
                              color: AppColors.brown.withOpacity(0.3),
                              width: 1),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(25),
                          child: _isUploading
                              ? const Center(child: CircularProgressIndicator())
                              : (dbChefImage != null && dbChefImage.isNotEmpty)
                                  ? Image.network(dbChefImage,
                                      fit: BoxFit.contain)
                                  : Icon(Icons.person_outline,
                                      size: 70, color: AppColors.brown),
                        ),
                      ),
                      Positioned(
                        bottom: -10,
                        right: -10,
                        child: GestureDetector(
                          onTap: _isUploading ? null : _pickAndUploadImage,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.brown,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 5)
                              ],
                            ),
                            child: const Icon(Icons.add_a_photo,
                                size: 20, color: Colors.white),
                          ),
                        ),
                      ),
                      if (dbChefImage != null &&
                          dbChefImage.isNotEmpty &&
                          !_isUploading)
                        Positioned(
                          top: -10,
                          left: -10,
                          child: GestureDetector(
                            onTap: _removeImage,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.red.shade400, width: 1.5),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 5)
                                ],
                              ),
                              child: Icon(Icons.delete_sweep,
                                  size: 18, color: Colors.red.shade400),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 70),
                  child: Divider(
                      color: AppColors.brown.withOpacity(0.2), thickness: 1),
                ),
                const SizedBox(height: 20),
                ProfileTextField(
                    label: "User Name",
                    text: dbUsername,
                    onSave: (val) => updateUserData('username', val)),
                ProfileTextField(
                    label: "Email",
                    text: dbEmail,
                    onSave: (val) => updateUserData('email', val)),
                ProfileTextField(
                    label: "Phone Number",
                    text: dbPhone,
                    onSave: (val) => updateUserData('phone', val)),
                ProfileTextField(
                    label: "Location",
                    text: dbLocation,
                    onSave: (val) => updateUserData('location', val)),
                ProfileTextField(
                    label: "Chef Specialty",
                    text: dbSpecialty,
                    onSave: (val) => updateUserData('specialty', val)),
                const SizedBox(height: 40),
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
                    child: const Text("Delete Account",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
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
          children: [
            const Text("To delete your account, please enter your password:"),
            TextField(controller: _passwordController, obscureText: true),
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
                Navigator.pop(context);
                _reauthenticateAndDelete(_passwordController.text);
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
