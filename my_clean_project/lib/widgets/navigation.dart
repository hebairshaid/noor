import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/user/home.dart';
// import 'package:matbakhi/screens/cart_fav/cart.dart';
import 'package:matbakhi/user/cart_fav/fav.dart';
import 'package:matbakhi/user/cart_fav/cart_screen.dart';
import 'package:matbakhi/user/profile/profile_user.dart';
import 'package:matbakhi/user/reorder_user.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

class Navigation extends StatelessWidget {
  final String userName;
  final String location;
  final String userEmail;
  final String userPhone;

  const Navigation(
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
        Home(),
        FavScreen(),
        CartScreen(),
        ReorderScreen(),
        ProfileUser(
          userName: userName,
          userEmail: userEmail,
          userPhone: userPhone,
          userLocation: location,
        ),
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
              Icons.favorite,
              size: responsiveHeight(context, 30),
              color: AppColors.textcolor,
            ),
          ),
          title: "Favourite",
          activeColorPrimary: AppColors.textcolor,
          inactiveColorPrimary: const Color.fromARGB(106, 61, 24, 5),
        ),
        PersistentBottomNavBarItem(
          icon: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(
              Icons.shopping_cart,
              size: responsiveHeight(context, 30),
              color: AppColors.textcolor,
            ),
          ),
          title: "Cart",
          activeColorPrimary: AppColors.textcolor,
          inactiveColorPrimary: const Color.fromARGB(106, 61, 24, 5),
        ),
        PersistentBottomNavBarItem(
          icon: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Icon(
              Icons.refresh_outlined,
              size: responsiveHeight(context, 30),
              color: AppColors.textcolor,
            ),
          ),
          title: "Reorder",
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
      backgroundColor: AppColors.btnColor,
      navBarStyle: NavBarStyle.style6,
    );
  }
}
