import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/chef/home2.dart';
import 'package:matbakhi/chef/orders/chef_order.dart';
import 'package:matbakhi/chef/chef_profile/chef_profile.dart';
import 'package:matbakhi/chef/orders/delivered.dart';
import 'package:matbakhi/chef/orders/preparing.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

class ChefNav extends StatelessWidget {
  final String userName;
  final String location;
  final String userEmail;
  final String userPhone;

  const ChefNav(
      {super.key,
      required this.userName,
      required this.location,
      required this.userEmail,
      required this.userPhone});

  @override
  Widget build(BuildContext context) {
    return PersistentTabView(
      context,
      screens: [
        const Home2(),
        const ChefOrdersScreen(),
        const PreparingOrdersScreen(),
        const DeliveredOrdersScreen(),
        ProfileChef(
            userName: userName,
            location: location,
            userEmail: userEmail,
            userPhone: userPhone)
      ],
      items: [
        PersistentBottomNavBarItem(
          icon: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(
              Icons.home_outlined,
              size: responsiveHeight(context, 30),
              color: AppColors.textcolor,
            ),
          ),
          title: "Home",
          activeColorPrimary: AppColors.textcolor,
          inactiveColorPrimary: const Color.fromARGB(106, 61, 24, 5),
        ),
        PersistentBottomNavBarItem(
          icon: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(
              Icons.restaurant_menu_outlined,
              size: responsiveHeight(context, 30),
              color: AppColors.textcolor,
            ),
          ),
          title: "Orders",
          activeColorPrimary: AppColors.textcolor,
          inactiveColorPrimary: const Color.fromARGB(106, 61, 24, 5),
        ),
        PersistentBottomNavBarItem(
          icon: Icon(Icons.soup_kitchen, color: AppColors.textcolor),
          title: "Preparing",
          activeColorPrimary: AppColors.textcolor,
          inactiveColorPrimary: const Color.fromARGB(106, 61, 24, 5),
        ),
        PersistentBottomNavBarItem(
          icon: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(
              Icons.done_all_rounded,
              size: responsiveHeight(context, 30),
              color: AppColors.textcolor,
            ),
          ),
          title: "Delivered",
          activeColorPrimary: AppColors.textcolor,
          inactiveColorPrimary: const Color.fromARGB(106, 61, 24, 5),
        ),
        PersistentBottomNavBarItem(
          icon: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(
              Icons.person_2_outlined,
              size: responsiveHeight(context, 30),
              color: AppColors.textcolor,
            ),
          ),
          title: "Profile",
          activeColorPrimary: AppColors.textcolor,
          inactiveColorPrimary: const Color.fromARGB(106, 61, 24, 5),
        ),
      ],
      backgroundColor: AppColors.chefNavBar,
      navBarStyle: NavBarStyle.style6,
    );
  }
}
