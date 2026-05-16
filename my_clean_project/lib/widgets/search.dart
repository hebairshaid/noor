import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';
import 'package:matbakhi/widgets/app_text.dart';
import 'package:matbakhi/user/search/search_page.dart';

class Search extends StatelessWidget {
  final double? width;
  const Search({super.key, this.width});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SearchPage()),
        );
      },
      child: Container(
        width: width ?? responsiveWidth(context, 320),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.btnColor,
          border: Border.all(color: const Color(0xFF3D1805), width: 1.0),
          borderRadius: BorderRadius.circular(50.0),
        ),
        child: Row(
          children: [
            Icon(
              Icons.search,
              size: responsiveWidth(context, 20),
              color: AppColors.textcolor,
            ),
            SizedBox(width: responsiveWidth(context, 10)),
            CustomAppText(
              text: "Search",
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
