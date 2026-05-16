import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';

enum ValidationType { email, password, details }

class AppTextField extends StatefulWidget {
  final ValidationType type;
  final String? hint;
  final TextEditingController? controller;
  final TextEditingController? matchController;
  final bool shouldValidate;

  const AppTextField({
    super.key,
    required this.type,
    this.hint,
    this.controller,
    this.matchController,
    this.shouldValidate = true,
  });

  @override
  AppTextFieldState createState() => AppTextFieldState();
}

class AppTextFieldState extends State<AppTextField> {
  String? errorMessage;
  bool obscureText = true;

  void validate(String value) {
    if (!widget.shouldValidate) return;

    setState(() {
      if (value.isEmpty) {
        errorMessage = "field required";
        return;
      }

      switch (widget.type) {
        case ValidationType.email:
          errorMessage = value.contains('@') ? null : "error email invalid";
          break;
        case ValidationType.details:
          errorMessage =
              value.length > 300 ? "Must be less than 300 words" : null;
          break;

        case ValidationType.password:
          final regex = RegExp(
            r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[\W_]).+$',
          );

          if (!regex.hasMatch(value)) {
            errorMessage = "error password invalid";
          } else if (widget.matchController != null &&
              value != widget.matchController!.text) {
            errorMessage = "passwords do not match";
          } else {
            errorMessage = null;
          }
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: responsiveWidth(context, 50),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          buildTextField(),
          if (errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 8, right: 8),
              child: Text(
                errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 13),
              ),
            ),
        ],
      ),
    );
  }

  Widget buildTextField() {
    final isDetails = widget.type == ValidationType.details;

    return Container(
      height: isDetails ? null : responsiveHeight(context, 55),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 252, 247, 230),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(150, 150, 150, 0.867),
            blurRadius: 10,
          ),
        ],
      ),
      child: isDetails
          ? ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: responsiveHeight(context, 55),
              ),
              child: Center(
                child: TextFormField(
                  controller: widget.controller,
                  onChanged: widget.shouldValidate ? validate : null,
                  textAlignVertical: TextAlignVertical.center,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  maxLines: null,
                  minLines: 1,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: responsiveWidth(context, 20),
                    ),
                    hintText: widget.hint ?? '',
                    hintStyle: TextStyle(color: AppColors.shadowColor),
                  ),
                ),
              ),
            )
          : TextFormField(
              controller: widget.controller,
              onChanged: widget.shouldValidate ? validate : null,
              obscureText:
                  widget.type == ValidationType.password ? obscureText : false,
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: responsiveWidth(context, 20),
                  // vertical: responsiveHeight(context, 30),
                ),
                hintText: widget.hint ?? '',
                hintStyle: TextStyle(color: AppColors.shadowColor),
                suffixIcon: widget.type == ValidationType.password
                    ? IconButton(
                        icon: Icon(
                          obscureText ? Icons.visibility_off : Icons.visibility,
                          color: Colors.grey,
                        ),
                        onPressed: () =>
                            setState(() => obscureText = !obscureText),
                      )
                    : null,
              ),
            ),
    );
  }
}
