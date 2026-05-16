import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';

class ChefPage extends StatefulWidget {
  final String name;
  final String description;
  final List topDishes;
  final String? chefImage;

  const ChefPage({
    super.key,
    required this.name,
    required this.description,
    required this.topDishes,
    this.chefImage,
  });

  @override
  State<ChefPage> createState() => _ChefPageState();
}

class _ChefPageState extends State<ChefPage> {
  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  void _addToCart(BuildContext context, String productName) async {
    if (currentUserId == null) return;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUserId)
        .update({
      'cart': FieldValue.arrayUnion([productName])
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text("$productName added!"),
            duration: const Duration(seconds: 1)),
      );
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

  void _showDishDetails(
      BuildContext context, Map<String, dynamic> dish, bool isFav) {
    List images = dish['images'] ?? [];
    String name = dish['item_name'] ?? 'Dish Name';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.zero,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 15),
            SizedBox(
              height: 220,
              width: double.maxFinite,
              child: Stack(
                children: [
                  images.isNotEmpty
                      ? PageView.builder(
                          controller: PageController(viewportFraction: 0.85),
                          itemCount: images.length,
                          itemBuilder: (context, index) {
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(15),
                                image: DecorationImage(
                                  image: NetworkImage(images[index]),
                                  fit: BoxFit.cover,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  )
                                ],
                              ),
                            );
                          },
                        )
                      : const Center(
                          child: Icon(Icons.image_not_supported, size: 50)),
                  Positioned(
                    top: 0,
                    right: 20,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: Colors.black.withOpacity(0.4),
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textcolor),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dish['description'] ?? 'No description available.',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${dish['price'] ?? '0'}',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textcolor),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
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

          return Scaffold(
            backgroundColor: AppColors.scaffoldBackgroundColor,
            body: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 280,
                  pinned: true,
                  backgroundColor: AppColors.scaffoldBackgroundColor,
                  leading: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircleAvatar(
                      backgroundColor: Colors.white.withOpacity(0.8),
                      child: IconButton(
                        icon: Icon(Icons.arrow_back_ios_new,
                            color: AppColors.textcolor, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.btnColor.withOpacity(0.5),
                            AppColors.scaffoldBackgroundColor
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 40),
                          Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: AppColors.textcolor, width: 2),
                              ),
                              child: Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.btnColor,
                                  image: (widget.chefImage != null &&
                                          widget.chefImage!.isNotEmpty)
                                      ? DecorationImage(
                                          image:
                                              NetworkImage(widget.chefImage!),
                                          fit: BoxFit.contain,
                                        )
                                      : null,
                                ),
                                child: (widget.chefImage == null ||
                                        widget.chefImage!.isEmpty)
                                    ? Icon(Icons.person,
                                        size: 60, color: AppColors.textcolor)
                                    : null,
                              )),
                          const SizedBox(height: 12),
                          Text(
                            widget.name,
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textcolor),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 40, vertical: 8),
                            child: Text(
                              widget.description,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textcolor.withOpacity(0.7),
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.btnColor.withOpacity(0.3),
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(30)),
                    ),
                    child: Text(
                      "Chef's Dishes",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textcolor),
                    ),
                  ),
                ),
                SliverPadding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 15,
                      crossAxisSpacing: 15,
                      childAspectRatio: 0.75,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        var dish = widget.topDishes[index];
                        String name = dish['item_name'] ?? 'Dish Name';
                        bool isFav = userFavs.contains(name);
                        String imageUrl = (dish['images'] != null &&
                                dish['images'].isNotEmpty)
                            ? dish['images'][0]
                            : "";

                        return GestureDetector(
                          onTap: () => _showDishDetails(context, dish, isFav),
                          child: Container(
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius:
                                            const BorderRadius.vertical(
                                                top: Radius.circular(20)),
                                        child: imageUrl.isNotEmpty
                                            ? Image.network(imageUrl,
                                                width: double.infinity,
                                                fit: BoxFit.cover)
                                            : Container(
                                                color: AppColors.btnColor,
                                                child: const Center(
                                                    child:
                                                        Icon(Icons.fastfood))),
                                      ),
                                      Positioned(
                                        top: 10,
                                        right: 10,
                                        child: GestureDetector(
                                          onTap: () =>
                                              _toggleFavorite(name, isFav),
                                          child: CircleAvatar(
                                            radius: 15,
                                            backgroundColor:
                                                Colors.white.withOpacity(0.9),
                                            child: Icon(
                                              isFav
                                                  ? Icons.favorite
                                                  : Icons.favorite_border,
                                              size: 18,
                                              color: isFav
                                                  ? Colors.red
                                                  : AppColors.textcolor,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '${dish['price'] ?? '0'}',
                                            style: TextStyle(
                                                color: AppColors.textcolor,
                                                fontWeight: FontWeight.w700),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: widget.topDishes.length,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 30)),
              ],
            ),
          );
        });
  }
}
