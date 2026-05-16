import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';
import 'package:matbakhi/user/search/chef_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';
  List<Map<String, dynamic>> _nearYou = [];
  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  @override
  void initState() {
    super.initState();
    _loadSearchHistory();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  Future<void> _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? historyString = prefs.getString('search_history');
    setState(() {
      if (historyString != null) {
        _nearYou = List<Map<String, dynamic>>.from(json.decode(historyString));
      }
    });
  }

  Future<void> _saveSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String historyJson = json.encode(_nearYou, toEncodable: (item) {
      if (item is Timestamp) return item.toDate().toIso8601String();
      return item;
    });
    await prefs.setString('search_history', historyJson);
  }

  void _addToHistory(Map<String, dynamic> item, String type) {
    setState(() {
      Map<String, dynamic> historyItem = Map<String, dynamic>.from(item);
      historyItem['search_type'] = type;

      _nearYou.removeWhere((element) {
        if (type == 'chef') {
          return element['username'] == item['username'];
        } else {
          return element['item_name'] == item['item_name'];
        }
      });

      _nearYou.insert(0, historyItem);
      if (_nearYou.length > 10) _nearYou.removeLast();
    });
    _saveSearchHistory();
  }

  void _deleteHistoryItem(int index) {
    setState(() {
      _nearYou.removeAt(index);
    });
    _saveSearchHistory();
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

  Future<void> _addToCart(Map<String, dynamic> product) async {
    if (currentUserId == null) return;
    final userDoc =
        FirebaseFirestore.instance.collection('users').doc(currentUserId);
    try {
      var userSnapshot = await userDoc.get();
      List<dynamic> currentCart = List.from(userSnapshot.get('cart') ?? []);
      String name = product['item_name'];

      int existingIndex = currentCart
          .indexWhere((element) => element is Map && element['name'] == name);

      if (existingIndex != -1) {
        currentCart[existingIndex]['quantity'] =
            (currentCart[existingIndex]['quantity'] ?? 0) + 1;
      } else {
        currentCart.add({
          'cartItemId': DateTime.now().millisecondsSinceEpoch.toString(),
          'name': name,
          'price': product['price'],
          'image': (product['images'] != null && product['images'].isNotEmpty)
              ? product['images'][0]
              : '',
          'quantity': 1,
          'addedAt': Timestamp.now(),
        });
      }
      await userDoc.update({'cart': currentCart});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("$name added to cart!"),
            backgroundColor: AppColors.brown),
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<Map<String, List<Map<String, dynamic>>>> _getCombinedResults() async {
    List<Map<String, dynamic>> foundChefs = [];
    List<Map<String, dynamic>> foundProducts = [];

    final snapshots = await Future.wait([
      FirebaseFirestore.instance.collection('chef').get(),
      FirebaseFirestore.instance.collection('food').get(),
    ]);

    for (var doc in snapshots[0].docs) {
      var data = doc.data() as Map<String, dynamic>;
      String username = data['username']?.toString().toLowerCase() ?? '';
      if (username.contains(_query.toLowerCase())) {
        foundChefs.add(data);
      }
    }

    for (var doc in snapshots[1].docs) {
      var categoryData = doc.data() as Map<String, dynamic>;
      categoryData.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          String itemName = value['item_name']?.toString().toLowerCase() ?? '';
          if (itemName.contains(_query.toLowerCase())) {
            foundProducts.add(value);
          }
        }
      });
    }

    return {'chefs': foundChefs, 'products': foundProducts};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackgroundColor,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot>(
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

            return Column(
              children: [
                _buildSearchBar(context),
                Expanded(
                  child: _query.isEmpty
                      ? _buildNearYou(context, userFavs)
                      : _buildFirestoreResults(context, userFavs),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFirestoreResults(BuildContext context, List userFavs) {
    return FutureBuilder<Map<String, List<Map<String, dynamic>>>>(
      future: _getCombinedResults(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final chefs = snapshot.data?['chefs'] ?? [];
        final products = snapshot.data?['products'] ?? [];

        if (chefs.isEmpty && products.isEmpty) {
          return _buildNoResults();
        }

        return ListView(
          padding: EdgeInsets.symmetric(
            horizontal: responsiveWidth(context, 16),
            vertical: responsiveHeight(context, 8),
          ),
          children: [
            if (chefs.isNotEmpty) ...[
              _buildSectionTitle('Chefs'),
              ...chefs.map((data) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildSellerCard(data, context, isHistory: false),
                  )),
            ],
            if (products.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildSectionTitle('Products'),
              ...products.map((data) {
                bool isFav = userFavs.contains(data['item_name']);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    onTap: () {
                      _addToHistory(data, 'product');
                      _showProductDetails(data, isFav);
                    },
                    child: _buildProductCard(data, isFav),
                  ),
                );
              }),
            ],
          ],
        );
      },
    );
  }

  Widget _buildNearYou(BuildContext context, List userFavs) {
    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: responsiveWidth(context, 16),
        vertical: responsiveHeight(context, 8),
      ),
      children: [
        if (_nearYou.isNotEmpty) _buildSectionTitle('Searched before'),
        ..._nearYou.asMap().entries.map((entry) {
          var item = entry.value;
          if (item['search_type'] == 'product') {
            bool isFav = userFavs.contains(item['item_name']);
            return Stack(
              children: [
                _buildProductCard(item, isFav),
                Positioned(
                  top: 5,
                  right: 5,
                  child: GestureDetector(
                    onTap: () => _deleteHistoryItem(entry.key),
                    child: CircleAvatar(
                      radius: 12,
                      backgroundColor: Colors.red.withOpacity(0.1),
                      child:
                          const Icon(Icons.close, size: 14, color: Colors.red),
                    ),
                  ),
                )
              ],
            );
          } else {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildSellerCard(item, context,
                  isHistory: true, index: entry.key),
            );
          }
        }),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: responsiveWidth(context, 16),
        vertical: responsiveHeight(context, 12),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Icon(
              Icons.arrow_back_ios,
              color: AppColors.textcolor,
              size: responsiveWidth(context, 20),
            ),
          ),
          SizedBox(width: responsiveWidth(context, 8)),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.btnColor,
                border: Border.all(
                    color: const Color.fromARGB(255, 61, 24, 5), width: 1.0),
                borderRadius: BorderRadius.circular(50.0),
              ),
              child: Row(
                children: [
                  Icon(Icons.search,
                      size: responsiveWidth(context, 20),
                      color: AppColors.textcolor),
                  SizedBox(width: responsiveWidth(context, 8)),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      style: const TextStyle(
                        color: Color.fromARGB(255, 61, 24, 5),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Search...',
                        hintStyle:
                            TextStyle(color: Color.fromARGB(150, 61, 24, 5)),
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                      child: Icon(Icons.close,
                          size: responsiveWidth(context, 18),
                          color: AppColors.textcolor),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          color: AppColors.textcolor,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSellerCard(Map<String, dynamic> seller, BuildContext context,
      {required bool isHistory, int? index}) {
    return GestureDetector(
      onTap: () {
        if (!isHistory) _addToHistory(seller, 'chef');
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChefPage(
              name: seller['username'] ?? 'Chef',
              description: seller['bio'] ?? '',
              topDishes: seller['items'] ?? [],
              chefImage: seller['chefimage'],
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.btnColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: const Color.fromARGB(60, 61, 24, 5), width: 0.8),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.btnColor.withOpacity(0.2),
                border: Border.all(
                    color: AppColors.textcolor.withOpacity(0.1), width: 1),
                image: (seller['chefimage'] != null &&
                        seller['chefimage'].toString().isNotEmpty)
                    ? DecorationImage(
                        image: NetworkImage(seller['chefimage']),
                        fit: BoxFit.cover)
                    : null,
              ),
              child: (seller['chefimage'] == null ||
                      seller['chefimage'].toString().isEmpty)
                  ? Icon(Icons.person,
                      color: AppColors.textcolor.withOpacity(0.5))
                  : null,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "@${seller['username'] ?? 'unknown'}",
                    style: TextStyle(
                        color: AppColors.textcolor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                  if (seller['specialty'] != null)
                    Text(
                      "Specialty: ${seller['specialty']}",
                      style: TextStyle(
                          color: AppColors.textcolor.withOpacity(0.7),
                          fontSize: 13),
                    ),
                ],
              ),
            ),
            if (isHistory)
              GestureDetector(
                onTap: () => _deleteHistoryItem(index!),
                child: Icon(Icons.close,
                    size: 18, color: Colors.red.withOpacity(0.7)),
              )
            else
              Icon(Icons.arrow_forward_ios_rounded,
                  size: 14, color: AppColors.textcolor.withOpacity(0.2)),
          ],
        ),
      ),
    );
  }

  void _showProductDetails(Map<String, dynamic> product, bool isFav) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 250,
                    child: (product['images'] != null &&
                            product['images'].isNotEmpty &&
                            product['images'][0] != null)
                        ? Image.network(product['images'][0],
                            width: double.infinity,
                            height: 250,
                            fit: BoxFit.cover)
                        : Container(
                            width: double.infinity,
                            height: 250,
                            color: Colors.grey[100],
                            child: const Icon(Icons.fastfood, size: 50)),
                  ),
                  Positioned(
                      right: 10,
                      top: 10,
                      child: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(
                              icon:
                                  const Icon(Icons.close, color: Colors.black),
                              onPressed: () => Navigator.pop(context)))),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(product['item_name'] ?? '',
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            product['description'] ?? '',
                            style: const TextStyle(
                                fontSize: 14, color: Colors.grey),
                            maxLines: 10,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav ? Colors.red : AppColors.brown),
                          onPressed: () =>
                              _toggleFavorite(product['item_name'], isFav),
                        ),
                        GestureDetector(
                          onTap: () => _addToCart(product),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                                color: AppColors.brown,
                                borderRadius: BorderRadius.circular(12)),
                            child: SizedBox(
                              width: responsiveWidth(context, 100),
                              child: const Icon(
                                Icons.shopping_cart_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product, bool isFav) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: (product['images'] != null &&
                      product['images'].isNotEmpty &&
                      product['images'][0] != null)
                  ? Image.network(product['images'][0],
                      width: 90, height: 90, fit: BoxFit.cover)
                  : Container(
                      width: 90,
                      height: 90,
                      color: Colors.grey[100],
                      child: const Icon(Icons.fastfood)),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product['item_name'] ?? '',
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      Expanded(
                        child: Text(product['description'] ?? '',
                            style: const TextStyle(
                                fontSize: 14, color: Colors.grey),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                  Text('${product['price']} JOD',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w900)),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.red : AppColors.brown),
                  onPressed: () => _toggleFavorite(product['item_name'], isFav),
                ),
                GestureDetector(
                  onTap: () => _addToCart(product),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: AppColors.brown,
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.add, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResults() => Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Text('No results found for "$_query"',
              style: const TextStyle(
                  color: Color.fromARGB(150, 61, 24, 5), fontSize: 14)),
        ),
      );
}
