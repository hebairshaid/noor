import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/widgets/apptext.dart';

class ProfileTextField extends StatelessWidget {
  final String label;
  final String text;
  final Function(String) onSave;

  const ProfileTextField({
    super.key,
    required this.label,
    required this.text,
    required this.onSave,
  });

  void _showEditDialog(BuildContext context) {
    TextEditingController dialogController = TextEditingController(text: text);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: Text("Edit $label", style: TextStyle(color: AppColors.brown)),
          content: TextField(
            controller: dialogController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: "Enter new $label",
              focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: AppColors.brown),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.brown),
              onPressed: () {
                onSave(dialogController.text);
                Navigator.pop(context);
              },
              child: const Text("Save", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 40, top: 10),
          child: AppText(text: label, padding: EdgeInsets.zero),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36.0, vertical: 8),
            child: InkWell(
              onTap: () => _showEditDialog(context),
              borderRadius: BorderRadius.circular(15),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(150, 150, 150, 0.2),
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        text,
                        style:
                            TextStyle(color: AppColors.textcolor, fontSize: 16),
                      ),
                    ),
                    Icon(Icons.edit_outlined, color: AppColors.brown, size: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
