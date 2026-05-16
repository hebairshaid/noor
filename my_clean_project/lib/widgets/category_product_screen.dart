import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/widgets/product_card.dart';

class CategoryProductsScreen extends StatefulWidget {
  final String categoryName;
  const CategoryProductsScreen({super.key, required this.categoryName});

  @override
  State<CategoryProductsScreen> createState() => _CategoryProductsScreenState();
}

class _CategoryProductsScreenState extends State<CategoryProductsScreen> {
  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;
  Map<String, dynamic>? _cachedFoodData;

  @override
  void initState() {
    super.initState();
    _fetchFoodData();
  }

  Future<void> _fetchFoodData() async {
    var doc = await FirebaseFirestore.instance
        .collection('food')
        .doc(widget.categoryName)
        .get();
    if (mounted) {
      setState(() {
        _cachedFoodData = doc.data() as Map<String, dynamic>?;
      });
    }
  }

  void _toggleFavorite(String productName, bool isCurrentlyFav) async {
    if (currentUserId == null) return;
    DocumentReference userRef =
        FirebaseFirestore.instance.collection('users').doc(currentUserId);

    await userRef.update({
      'fav': isCurrentlyFav
          ? FieldValue.arrayRemove([productName])
          : FieldValue.arrayUnion([productName])
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: AppColors.brown),
            onPressed: () => Navigator.pop(context)),
        title: Text(widget.categoryName.toUpperCase(),
            style: const TextStyle(
                color: AppColors.brown,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2)),
      ),
      body: _cachedFoodData == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.brown))
          : StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(currentUserId)
                  .snapshots(),
              builder: (context, userSnapshot) {
                List userFavs = [];
                if (userSnapshot.hasData && userSnapshot.data!.exists) {
                  userFavs = (userSnapshot.data!.data()
                          as Map<String, dynamic>)['fav'] ??
                      [];
                }

                List<String> productNames = _cachedFoodData!.keys.toList();

                return ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: productNames.length,
                  itemBuilder: (context, index) {
                    String name = productNames[index];
                    var data = _cachedFoodData![name];
                    bool isFav = userFavs.contains(name);
                    List allImages = (data['images'] != null)
                        ? (data['images'] as List)
                        : [];
                    String firstImage =
                        allImages.isNotEmpty ? allImages[0] : "";

                    return ProductCard(
                      title: name,
                      image: (data['images'] as List).isNotEmpty
                          ? data['images'][0]
                          : "",
                      allImages: data['images'] ?? [],
                      ingredients: data['description'] ?? '',
                      price: double.tryParse(data['price']
                              .toString()
                              .replaceAll('JOD', '')
                              .trim()) ??
                          0.0,
                      isFavorite: isFav,
                      onFavoriteTap: () => _toggleFavorite(name, isFav),
                      onAddTap: () async {
                        if (currentUserId == null) return;
                        final userDoc = FirebaseFirestore.instance
                            .collection('users')
                            .doc(currentUserId);
                        try {
                          var userSnapshot = await userDoc.get();
                          List<dynamic> currentCart =
                              List.from(userSnapshot.get('cart') ?? []);
                          int existingIndex = currentCart.indexWhere(
                              (element) =>
                                  element is Map && element['name'] == name);

                          if (existingIndex != -1) {
                            currentCart[existingIndex]['quantity'] =
                                (currentCart[existingIndex]['quantity'] ?? 0) +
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
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("$name added successfully!"),
                                backgroundColor: AppColors.brown,
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          }
                        } catch (error) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text("Failed to add. Please try again.")),
                          );
                        }
                      },
                    );
                  },
                );
              },
            ),
    );
  }
}
