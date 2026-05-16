import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:matbakhi/classes/colors.dart';

class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  String? selectedCategory;
  List<XFile> images = [];
  final ImagePicker _picker = ImagePicker();
  bool isLoading = false;

  final List<String> categories = [
    'beef',
    'burger',
    'chicken',
    'dessert',
    'diet',
    'drink',
    'pasta',
    'pizza',
    'salad'
  ];

  Future<void> pickImages() async {
    try {
      final List<XFile> selectedImages = await _picker.pickMultiImage();
      if (selectedImages.isNotEmpty) {
        if (images.length + selectedImages.length > 5) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text("Maximum 5 images allowed"),
                backgroundColor: Colors.red),
          );
        } else {
          setState(() => images.addAll(selectedImages));
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Error picking images")));
    }
  }

  Future<List<String>> uploadImages() async {
    List<String> urls = [];
    String apiKey = "e6991dded305d586b36790b39116e206";

    for (var image in images) {
      try {
        var request = http.MultipartRequest(
            'POST', Uri.parse('https://api.imgbb.com/1/upload?key=$apiKey'));
        request.files
            .add(await http.MultipartFile.fromPath('image', image.path));

        var response = await request.send();
        if (response.statusCode == 200) {
          var responseData = await response.stream.bytesToString();
          var jsonResponse = json.decode(responseData);
          urls.add(jsonResponse['data']['url']);
        }
      } catch (e) {
        debugPrint("Upload error: $e");
      }
    }
    return urls;
  }

  Future<void> addItem() async {
    if (selectedCategory == null ||
        _nameController.text.isEmpty ||
        _priceController.text.isEmpty ||
        images.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Fill all fields and add images")));
      return;
    }
    setState(() => isLoading = true);
    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;
      List<String> imageUrls = await uploadImages();

      if (imageUrls.isEmpty) {
        throw Exception("Failed to upload images");
      }

      Map<String, dynamic> itemData = {
        'item_name': _nameController.text,
        'description': _descController.text,
        'price': "${_priceController.text} JOD",
        'category': selectedCategory,
        'images': imageUrls,
        'chef_id': uid,
        'createdAt': DateTime.now().toIso8601String(),
      };

      await FirebaseFirestore.instance
          .collection('food')
          .doc(selectedCategory)
          .set({
        _nameController.text: itemData,
      }, SetOptions(merge: true));

      await FirebaseFirestore.instance.collection('chef').doc(uid).update({
        'items': FieldValue.arrayUnion([itemData])
      });

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chefBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.chefBackgroundColor,
        elevation: 0,
        title: Text("Add Item",
            style: TextStyle(
                color: AppColors.textcolor, fontWeight: FontWeight.bold)),
        leading: IconButton(
            icon: Icon(Icons.arrow_back_ios, color: AppColors.textcolor),
            onPressed: () => Navigator.pop(context)),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 110,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: images.length + 1,
                      itemBuilder: (context, index) {
                        if (index == images.length) {
                          return GestureDetector(
                            onTap: pickImages,
                            child: Container(
                              width: 100,
                              margin: const EdgeInsets.only(right: 10),
                              decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(15)),
                              child: const Icon(Icons.add_a_photo),
                            ),
                          );
                        }
                        return Stack(
                          children: [
                            Container(
                              width: 100,
                              margin: const EdgeInsets.only(right: 10),
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(15),
                                  image: DecorationImage(
                                      image:
                                          FileImage(File(images[index].path)),
                                      fit: BoxFit.cover)),
                            ),
                            Positioned(
                                right: 5,
                                top: 0,
                                child: IconButton(
                                    icon: const Icon(Icons.cancel,
                                        color: Colors.red),
                                    onPressed: () => setState(
                                        () => images.removeAt(index)))),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                        labelText: "Category",
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15))),
                    items: categories
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => selectedCategory = v),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                          labelText: "Item Name",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15)))),
                  const SizedBox(height: 15),
                  TextField(
                      controller: _descController,
                      maxLines: 3,
                      decoration: InputDecoration(
                          labelText: "Description",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15)))),
                  const SizedBox(height: 15),
                  TextField(
                      controller: _priceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                          labelText: "Price",
                          suffixText: "JOD",
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15)))),
                  const SizedBox(height: 30),
                  SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(255, 140, 177, 142)),
                          onPressed: addItem,
                          child: const Text("Save Item",
                              style: TextStyle(color: Colors.white)))),
                ],
              ),
            ),
    );
  }
}
