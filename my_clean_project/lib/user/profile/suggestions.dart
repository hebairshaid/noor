import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';

class SuggestionsScreen extends StatefulWidget {
  const SuggestionsScreen({super.key});

  @override
  State<SuggestionsScreen> createState() => _SuggestionsScreenState();
}

class _SuggestionsScreenState extends State<SuggestionsScreen> {
  final TextEditingController _suggestionController = TextEditingController();
  bool _isLoading = false;

  Future<void> submitSuggestion() async {
    if (_suggestionController.text.trim().isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final firestore = FirebaseFirestore.instance;
      final collectionRef = firestore.collection('suggestions');

      await firestore.runTransaction((transaction) async {
        QuerySnapshot snapshot = await collectionRef.get();
        int nextNumber = snapshot.docs.length + 1;

        DocumentReference newDoc = collectionRef.doc('suggestion $nextNumber');

        transaction.set(newDoc, {
          'suggestion': _suggestionController.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      });

      _suggestionController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Thank you! Your suggestion was submitted.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          AppColors.scaffoldBackgroundColor, 
      appBar: AppBar(
        title: const Text("Suggestion"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textcolor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Share your thoughts",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.textcolor,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "We'd love to hear your suggestions to improve our app.",
              style: TextStyle(
                  fontSize: 16, color: Color.fromARGB(255, 127, 126, 126)),
            ),
            const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: _suggestionController,
                maxLines: 6,
                style: const TextStyle(fontSize: 16),
                decoration: InputDecoration(
                  hintText: "Type your suggestion here...",
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.all(20),
                ),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: responsiveHeight(context, 70),
              child: ElevatedButton(
                onPressed: _isLoading ? null : submitSuggestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.textcolor,   
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Submit",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
