import 'package:flutter/material.dart';
import 'package:matbakhi/widgets/app_text.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/widgets/outlined_button.dart';
import 'package:matbakhi/screens/login.dart';
import 'package:matbakhi/chef/chef_profile/chef_profile_screen.dart';
import 'package:matbakhi/user/profile/change_pass_screen.dart';

class ProfileChef extends StatefulWidget {
  final String userName;
  final String location;
  final String userEmail;
  final String userPhone;

  const ProfileChef(
      {super.key,
      required this.userName,
      required this.location,
      required this.userEmail,
      required this.userPhone});

  @override
  State<ProfileChef> createState() => _ProfileChefState();
}

class _ProfileChefState extends State<ProfileChef> {
  final Color customColor = Color.fromARGB(180, 61, 24, 5);
  bool isNotificationsEnabled = true;

  @override
  Widget build(context) {
    return Scaffold(
      backgroundColor: AppColors.chefBackgroundColor,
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
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: CustomButton(
                    
                    text: "Edit Profile",
                    fontSize: 22,
                    iconData: Icons.edit,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => ChefProfileScreen(
                                  location: widget.location,
                                  email: widget.userEmail,
                                  phone: widget.userPhone,
                                  userName: '',
                                  speacility: '',
                                )),
                      );
                    },
                    radius: 40,
                    height: 60,
                    textColor: customColor,
                    buttonColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: CustomButton(
                    text: "Change Password",
                    fontSize: 22,
                    iconData: Icons.lock_outline,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const ChangePasswordScreen()),
                      );
                    },
                    radius: 40,
                    height: 60,
                    textColor: customColor,
                    buttonColor: Colors.white,
                  ),
                ),
              ],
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
                      activeColor: const Color.fromARGB(255, 140, 177, 142),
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
            const SizedBox(height: 30),
            CustomButton(
              text: "Sign Out",
              fontSize: 22,
              iconData: Icons.logout,
              onTap: () {
                Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (_) => const Login(),
                  ),
                  (route) => false,
                );
              },
              radius: 40,
              width: 260,
              height: 55,
              textColor: customColor,
              buttonColor: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
