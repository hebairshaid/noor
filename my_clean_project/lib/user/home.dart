import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/widgets/category_product_screen.dart';
import 'package:matbakhi/widgets/categorybutton.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/widgets/product_card.dart';
import 'package:matbakhi/screens/welcome.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;
  List<Map<String, dynamic>> _recommendedProducts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRecommendedProducts();
  }

  Future<void> _fetchRecommendedProducts() async {
    try {
      var categoriesSnapshot =
          await FirebaseFirestore.instance.collection('food').get();
      List<Map<String, dynamic>> allProducts = [];

      for (var doc in categoriesSnapshot.docs) {
        Map<String, dynamic> productsInCat = doc.data();
        productsInCat.forEach((name, details) {
          if (details is Map) {
            allProducts.add({
              'name': name,
              'details': details,
              'category': doc.id,
            });
          }
        });
      }

      allProducts.shuffle(Random());
      if (mounted) {
        setState(() {
          _recommendedProducts = allProducts.take(5).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _toggleFavorite(String productName, bool isCurrentlyFav) async {
    if (currentUserId == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUserId)
        .update({
      'fav': isCurrentlyFav
          ? FieldValue.arrayRemove([productName])
          : FieldValue.arrayUnion([productName])
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> categories = [
      {
        "title": "Burger",
        "image": 'assets/added_images/Screenshot 2026-04-09 142126.png'
      },
      {
        "title": "Pizza",
        "image": 'assets/added_images/Screenshot 2026-04-09 142108.png'
      },
      {
        "title": "Pasta",
        "image": 'assets/added_images/Screenshot 2026-04-09 142156.png'
      },
      {"title": "Salad", "image": 'assets/images/salad.png'},
      {"title": "Drinks", "image": 'assets/added_images/image.png'},
      {
        "title": "Sushi",
        "image": 'assets/added_images/Screenshot 2026-04-09 141924.png'
      },
      {
        "title": "Chicken",
        "image":
            'assets/added_images/chicken-with-citruses-spices-white (1).jpg'
      },
      {
        "title": "Beef",
        "image": 'assets/added_images/Screenshot 2026-04-09 141808.png'
      },
      {"title": "Dessert", "image": 'assets/images/sweet.png'},
      {
        "title": "Diet",
        "image": 'assets/added_images/Screenshot 2026-04-09 142231.png'
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackgroundColor,
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUserId)
            .snapshots(),
        builder: (context, userSnapshot) {
          List userFavs = [];
          if (userSnapshot.hasData && userSnapshot.data!.exists) {
            userFavs =
                (userSnapshot.data!.data() as Map<String, dynamic>)['fav'] ??
                    [];
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Welcome(),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text('Categories',
                        style: TextStyle(
                            color: Color(0xFF3D1805),
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                  ),
                  SizedBox(
                    height: 120,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Categorybutton(
                            title: categories[index]['title']!,
                            image: categories[index]['image']!,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CategoryProductsScreen(
                                      categoryName: categories[index]['title']!
                                          .toLowerCase()),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Divider(color: Colors.grey, thickness: 1),
                  ),
                  const Text('Recommended',
                      style: TextStyle(
                          color: Color(0xFF3D1805),
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFF3D1805)))
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _recommendedProducts.length,
                          itemBuilder: (context, index) {
                            var product = _recommendedProducts[index];
                            String name = product['name'];
                            var data = product['details'];
                            bool isFav = userFavs.contains(name);

                            List allImages = (data['images'] != null)
                                ? (data['images'] as List)
                                : [];
                            String firstImage =
                                allImages.isNotEmpty ? allImages[0] : "";

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 5),
                              child: ProductCard(
                                title: name,
                                image: firstImage,
                                allImages: allImages,
                                ingredients: data['description'] ?? '',
                                price: double.tryParse(data['price']
                                        .toString()
                                        .replaceAll('JOD', '')
                                        .trim()) ??
                                    0.0,
                                isFavorite: isFav,
                                rating: (data['averageRating'] as num? ?? 0.0)
                                    .toDouble(),
                                ratingCount:
                                    (data['ratingCount'] as num? ?? 0).toInt(),
                                onFavoriteTap: () =>
                                    _toggleFavorite(name, isFav),
                                onAddTap: () async {
                                  if (currentUserId == null) return;
                                  final userDoc = FirebaseFirestore.instance
                                      .collection('users')
                                      .doc(currentUserId);
                                  try {
                                    var userSnapshot = await userDoc.get();
                                    List<dynamic> currentCart = List.from(
                                        userSnapshot.get('cart') ?? []);
                                    int existingIndex = currentCart.indexWhere(
                                        (element) =>
                                            element is Map &&
                                            element['name'] == name);

                                    if (existingIndex != -1) {
                                      currentCart[existingIndex]['quantity'] =
                                          (currentCart[existingIndex]
                                                      ['quantity'] ??
                                                  0) +
                                              1;
                                    } else {
                                      currentCart.add({
                                        'cartItemId': DateTime.now()
                                            .millisecondsSinceEpoch
                                            .toString(),
                                        'name': name,
                                        'price': data['price'],
                                        'image': firstImage,
                                        'quantity': 1,
                                        'addedAt': Timestamp.now(),
                                      });
                                    }
                                    await userDoc.update({'cart': currentCart});
                                    if (mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content:
                                              Text("$name added successfully!"),
                                          backgroundColor: AppColors.brown,
                                          duration: const Duration(seconds: 1),
                                        ),
                                      );
                                    }
                                  } catch (error) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              "Failed to add. Please try again.")),
                                    );
                                  }
                                },
                              ),
                            );
                          },
                        ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
