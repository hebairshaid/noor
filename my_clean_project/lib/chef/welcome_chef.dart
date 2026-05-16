import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/chef/search_chef.dart';

class ChefWelcome extends StatelessWidget {
  const ChefWelcome({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.chefBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Welcome !',
                style: TextStyle(
                  color: Color.fromARGB(255, 61, 24, 5),
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Image.asset(
                'assets/images/chat image.png',
                width: 120,
                height: 120,
              ),
              Expanded(child: ChefSearch()),
            ],
          ),
        ],
      ),
    );
  }
}

