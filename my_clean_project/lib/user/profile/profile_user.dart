import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/user/profile/suggestions.dart';
import 'package:matbakhi/widgets/app_text.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/widgets/outlined_button.dart';
import 'package:matbakhi/screens/login.dart';
import 'package:matbakhi/user/orders_list.dart';
import 'package:matbakhi/user/profile/change_pass_screen.dart';
import 'package:matbakhi/user/profile/edit_profile.dart';

class ProfileUser extends StatefulWidget {
  final String userName;
  final String userEmail;
  final String userPhone;
  final String userLocation;

  const ProfileUser({
    super.key,
    required this.userName,
    required this.userEmail,
    required this.userPhone,
    required this.userLocation,
  });

  @override
  State<ProfileUser> createState() => _ProfileUserState();
}

class _ProfileUserState extends State<ProfileUser> {
  final Color customColor = const Color.fromARGB(180, 61, 24, 5);

  bool isNotificationsEnabled = true;

  @override
  Widget build(context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 80),
            Center(
              child: Image.asset(
                'assets/images/chat image.png',
                width: 160,
                height: 160,
              ),
            ),
            const SizedBox(height: 15),
            CustomAppText(
              text: widget.userName,
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: customColor,
              fontFamily: 'Cairo',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            _buildProfileButton(
              text: "Edit Profile",
              icon: Icons.edit,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ProfileScreen(
                      userName: widget.userName,
                      email: widget.userEmail,
                      phone: widget.userPhone,
                      location: widget.userLocation,
                    ),
                  ),
                );
              },
            ),
            _buildProfileButton(
              text: "My Orders",
              icon: Icons.local_shipping_outlined,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const OrdersListScreen()),
                );
              },
            ),
            _buildProfileButton(
              text: "Change Password",
              icon: Icons.lock_outline,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const ChangePasswordScreen()),
                );
              },
            ),
            _buildProfileButton(
              text: "Suggesstions",
              icon: Icons.move_to_inbox_outlined,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const SuggestionsScreen()),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(40),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isNotificationsEnabled
                              ? Icons.notifications_active_outlined
                              : Icons.notifications_off_outlined,
                          color: customColor,
                          size: 28,
                        ),
                        const SizedBox(width: 15),
                        CustomAppText(
                          text: "Notifications",
                          fontSize: 20,
                          color: customColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ],
                    ),
                    Switch(
                      value: isNotificationsEnabled,
                      activeColor: customColor,
                      onChanged: (bool value) {
                        setState(() {
                          isNotificationsEnabled = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
            CustomButton(
              text: "Sign Out",
              fontSize: 22,
              iconData: Icons.logout,
              onTap: () {
                FirebaseAuth.instance.signOut();
                Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const Login()),
                  (route) => false,
                );
              },
              radius: 40,
              width: 260,
              height: 55,
              textColor: customColor,
              buttonColor: Colors.white,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileButton(
      {required String text,
      required IconData icon,
      required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 20),
      child: CustomButton(
        text: text,
        fontSize: 22,
        iconData: icon,
        onTap: onTap,
        radius: 40,
        height: 60,
        width: double.infinity,
        textColor: customColor,
        buttonColor: Colors.white,
      ),
    );
  }
}
