import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/chef/search_page_chef.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';
import 'package:matbakhi/widgets/app_text.dart';

class ChefSearch extends StatelessWidget {
  final double? width;
  const ChefSearch({super.key, this.width});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ChefSearchPage()),
        );
      },
      child: Container(
        width: width ?? responsiveWidth(context, 320),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.chefBtnBackgroundColor,
          boxShadow: const [BoxShadow(blurStyle: BlurStyle.inner)],
          border: Border.all(color: const Color(0xFF3D1805), width: 1.0),
          borderRadius: BorderRadius.circular(50.0),
        ),
        child: Row(
          children: [
            Icon(Icons.search, size: 20, color: AppColors.textcolor),
            const SizedBox(width: 10),
            CustomAppText(
              text: "Search for meals...",
              textAlign: TextAlign.left,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF3D1805),
            ),
          ],
        ),
      ),
    );
  }
}
