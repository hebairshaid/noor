import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/widgets/product_card.dart';

class FavScreen extends StatefulWidget {
  const FavScreen({super.key});

  @override
  State<FavScreen> createState() => _FavScreenState();
}

class _FavScreenState extends State<FavScreen> {
  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  List<Map<String, dynamic>> _cachedItems = [];
  bool _isFirstLoad = true;
  
  void _removeFromFav(String productName) async {
    if (currentUserId == null) return;

    setState(() {
      _cachedItems.removeWhere((item) => item['name'] == productName);
    });

    await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUserId)
        .update({
      'fav': FieldValue.arrayRemove([productName])
    });
  }

    void _addToCart(Map<String, dynamic> item) async {
      if (currentUserId == null) return;

      final userDoc =
          FirebaseFirestore.instance.collection('users').doc(currentUserId);
      String name = item['name'];

      try {
        var userSnapshot = await userDoc.get();
        List<dynamic> currentCart = List.from(userSnapshot.get('cart') ?? []);

        int existingIndex = currentCart
            .indexWhere((element) => element is Map && element['name'] == name);

        if (existingIndex != -1) {
          currentCart[existingIndex]['quantity'] =
              (currentCart[existingIndex]['quantity'] ?? 0) + 1;
        } else {
          currentCart.add({
            'cartItemId': DateTime.now().millisecondsSinceEpoch.toString(),
            'name': name,
            'price': item['price'],
            'image': item['image'],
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
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Failed to add. Please try again.")),
          );
        }
      }
    }

  @override
  Widget build(BuildContext context) {
    if (currentUserId == null) {
      return const Scaffold(body: Center(child: Text("Please login first")));
    }

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("My Favorites",
            style: TextStyle(
                color: Color(0xFF3D1805), fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUserId)
            .snapshots(),
        builder: (context, userSnapshot) {
          if (userSnapshot.connectionState == ConnectionState.waiting &&
              _isFirstLoad) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.brown));
          }

          if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
            return _buildEmptyWidget();
          }

          List favNames =
              (userSnapshot.data!.data() as Map<String, dynamic>)['fav'] ?? [];
          if (favNames.isEmpty) return _buildEmptyWidget();

          return FutureBuilder<List<Map<String, dynamic>>>(
            future: _fetchFavDetails(favNames),
            builder: (context, detailsSnapshot) {
              if (detailsSnapshot.connectionState == ConnectionState.waiting &&
                  _isFirstLoad) {
                return const Center(
                    child: CircularProgressIndicator(color: AppColors.brown));
              }

              if (detailsSnapshot.hasData) {
                _cachedItems = detailsSnapshot.data!;
                _isFirstLoad = false;
              }

              if (_cachedItems.isEmpty) return _buildEmptyWidget();

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _cachedItems.length,
                itemBuilder: (context, index) {
                  var item = _cachedItems[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ProductCard(
                      title: item['name'],
                      image: item['image'],
                      ingredients: item['description'] ?? '',
                      price: item['price'],
                      isFavorite: true,
                      rating: item['averageRating'] ?? 0.0,
                      ratingCount: item['ratingCount'] ?? 0,
                      onFavoriteTap: () => _removeFromFav(item['name']),
                      onAddTap: () => _addToCart(item),
                      allImages: item['allImages'] ?? [],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _fetchFavDetails(List names) async {
    List<Map<String, dynamic>> details = [];
    var categories = [
      'beef',
      'burger',
      'chicken',
      'dessert',
      'diet',
      'drinks',
      'pasta',
      'pizza',
      'salad'
    ];

    final categoryDocs = await Future.wait(categories.map(
        (cat) => FirebaseFirestore.instance.collection('food').doc(cat).get()));

    for (var doc in categoryDocs) {
      if (doc.exists) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

        data.forEach((key, value) {
          if (value is Map && names.contains(key)) {
            List images = value['images'] ?? [];
            double priceValue = double.tryParse(
                    value['price'].toString().replaceAll('JOD', '').trim()) ??
                0.0;

            details.add({
              'name': key,
              'price': priceValue,
              'description': value['description'] ?? '',
              'image': images.isNotEmpty
                  ? images[0]
                  : 'assets/images/placeholder.png',
              'allImages': images,
              'averageRating':
                  (value['averageRating'] as num? ?? 0.0).toDouble(),
              'ratingCount': (value['ratingCount'] as num? ?? 0).toInt(),
            });
          }
        });
      }
    }
    return details;
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 100, color: Colors.grey[300]),
          const SizedBox(height: 10),
          const Text("Your favorite list is empty!",
              style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }
}
