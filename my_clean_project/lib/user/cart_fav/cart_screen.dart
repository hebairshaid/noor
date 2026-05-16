import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/user/checkout_screen.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';
import '../../classes/colors.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  void _updateQuantity(Map<String, dynamic> item, bool isIncrement) async {
    if (currentUserId == null) return;

    final userDoc =
        FirebaseFirestore.instance.collection('users').doc(currentUserId);
    var snap = await userDoc.get();
final data = snap.data() as Map<String, dynamic>?;
List<dynamic> cart = List.from(data?['cart'] ?? []);

    int index = cart.indexWhere((element) =>
        element is Map && element['cartItemId'] == item['cartItemId']);

    if (index != -1) {
      if (isIncrement) {
        cart[index]['quantity']++;
      } else {
        if (cart[index]['quantity'] > 1) {
          cart[index]['quantity']--;
        } else {
          cart.removeAt(index);
        }
      }
      await userDoc.update({'cart': cart});
    }
  }

  @override
  Widget build(BuildContext context) {
    if (currentUserId == null) {
      return const Scaffold(body: Center(child: Text("Please login first")));
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text('My Cart',
            style: TextStyle(
                color: AppColors.brown,
                fontWeight: FontWeight.w800,
                fontSize: 24)),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(currentUserId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.brown));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) return _emptyCart();

final docData = snapshot.data!.data() as Map<String, dynamic>?;
List<dynamic> rawCart = docData?['cart'] ?? [];
          List<Map<String, dynamic>> cartItems = [];
          for (var item in rawCart) {
            if (item is Map<String, dynamic>) {
              cartItems.add(item);
            }
          }

          if (cartItems.isEmpty) return _emptyCart();

          double totalSum = cartItems.fold(0, (sum, item) {
            var priceValue = item['price'] ?? 0.0;
            double price = double.tryParse(
                    priceValue.toString().replaceAll('JOD', '').trim()) ??
                0.0;
            return sum + (price * (item['quantity'] ?? 1));
          });

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  itemCount: cartItems.length,
                  itemBuilder: (context, index) =>
                      _buildModernCartItem(cartItems[index]),
                ),
              ),
              _buildBottomSummary(totalSum, cartItems),
            ],
          );
        },
      ),
    );
  }

  Widget _buildModernCartItem(Map<String, dynamic> item) {
    var priceValue = item['price'] ?? 0.0;
    double price =
        double.tryParse(priceValue.toString().replaceAll('JOD', '').trim()) ??
            0.0;
    int qty = item['quantity'] ?? 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5))
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              item['image'] ?? "",
              width: responsiveWidth(context, 85),
              height: responsiveHeight(context, 85),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                  width: responsiveWidth(context, 85),
                  height: responsiveHeight(context, 85),
                  color: Colors.grey[200],
                  child: const Icon(Icons.fastfood)),
            ),
          ),
          SizedBox(width: responsiveWidth(context, 15)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['name'] ?? "Unknown",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: AppColors.brown)),
                const SizedBox(height: 5),
                Text("${price.toStringAsFixed(2)} JOD",
                    style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                SizedBox(height: responsiveHeight(context, 15)),
                Row(
                  children: [
                    _qtyBtn(Icons.remove, () => _updateQuantity(item, false)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      child: Text("$qty",
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    _qtyBtn(Icons.add, () => _updateQuantity(item, true)),
                  ],
                )
              ],
            ),
          ),
          Text("${(price * qty).toStringAsFixed(2)} JOD",
              style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  color: AppColors.brown)),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: AppColors.brown.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 14, color: AppColors.brown),
        ),
      );

  Widget _buildBottomSummary(double total, List<Map<String, dynamic>> items) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(35)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Total Amount",
                  style: TextStyle(fontSize: 16, color: Colors.grey)),
              Text("${total.toStringAsFixed(2)} JOD",
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brown)),
            ],
          ),
          SizedBox(height: responsiveHeight(context, 20)),
          SizedBox(
            width: double.infinity,
            height: responsiveHeight(context, 60),
            child: ElevatedButton(
              onPressed: () {
                if (items.isNotEmpty) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CheckoutScreen(
                        items: items.map((e) {
                          var p = e['price'] ?? 0.0;
                          double cleanPrice = double.tryParse(
                                  p.toString().replaceAll('JOD', '').trim()) ??
                              0.0;
                          return {
                            'name': e['name'] ?? "Unknown",
                            'price': cleanPrice,
                            'quantity': (e['quantity'] ?? 1) is int
                                ? e['quantity']
                                : int.tryParse(e['quantity'].toString()) ?? 1,
                            'image': e['image'] ?? "",
                          };
                        }).toList(),
                        total: total,
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brown,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                elevation: 0,
              ),
              child: const Text("Checkout Now",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
            ),
          )
        ],
      ),
    );
  }

  Widget _emptyCart() => Center(
          child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart_outlined, size: 60, color: Colors.grey[300]),
          SizedBox(height: responsiveHeight(context, 15)),
          const Text("Your cart is empty!",
              style: TextStyle(fontSize: 16, color: Colors.grey)),
        ],
      ));
}
