import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';

class AppText extends StatelessWidget {
  const AppText({
    super.key,
    required this.text,
    this.style,
    this.padding,
    this.textAlign,
    this.maxLines,
  });
  final String text;
  final int? maxLines;
  final TextStyle? style;
  final EdgeInsets? padding;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          padding ?? const EdgeInsets.symmetric(vertical: 10, horizontal: 45),
      child: Text(
        text,
        maxLines: maxLines ?? 10,
        overflow: TextOverflow.ellipsis,
        softWrap: true,
        textAlign: textAlign ?? TextAlign.start,
        style: TextStyle(color: AppColors.textcolor),
      ),
    );
  }
}

class AppText2 extends StatelessWidget {
  const AppText2({
    super.key,
    required this.text,
    this.padding,
    this.isBold = false,
  });

  final String text;
  final EdgeInsets? padding;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          padding ?? const EdgeInsets.symmetric(vertical: 10, horizontal: 45),
      child: Text(
        text,
        maxLines: null,
        overflow: TextOverflow.visible,
        softWrap: true,
        style: TextStyle(
          color: AppColors.textcolor,
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
