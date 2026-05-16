import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/widgets/search.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';

class Welcome extends StatelessWidget {
  const Welcome({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.scaffoldBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: responsiveHeight(context, 50)),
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
          SizedBox(height: 2),
          Row(
            children: [
              Image.asset(
                'assets/images/chat image.png',
                width: 120,
                height: 120,
              ),
              SizedBox(width: 0),
              Expanded(child: Search()),
            ],
          ),
        ],
      ),
    );
  }
}
