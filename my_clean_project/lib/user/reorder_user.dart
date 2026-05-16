import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import '../../classes/colors.dart';

class ReorderScreen extends StatelessWidget {
  final PersistentTabController? controller;
  const ReorderScreen({super.key, this.controller});

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  void _reorderItems(BuildContext context, List items) async {
    try {
      final userDoc = FirebaseFirestore.instance.collection('users').doc(uid);

      var userSnapshot = await userDoc.get();
      List<dynamic> currentCart = List.from(userSnapshot.get('cart') ?? []);

      for (var newItem in items) {
        String name = newItem['name'] ?? "Unknown";
        var rawQty = newItem['qty'] ?? newItem['quantity'] ?? 1;
        int qtyToAdd = int.tryParse(rawQty.toString()) ?? 1;

        int existingIndex = currentCart
            .indexWhere((element) => element is Map && element['name'] == name);

        if (existingIndex != -1) {
          currentCart[existingIndex]['quantity'] =
              (currentCart[existingIndex]['quantity'] ?? 0) + qtyToAdd;
        } else {
          currentCart.add({
            'cartItemId': "${DateTime.now().millisecondsSinceEpoch}_$name",
            'name': name,
            'price': newItem['price'] ?? "0 JOD",
            'image': newItem['image'] ?? "",
            'quantity': qtyToAdd,
            'addedAt': Timestamp.now(),
          });
        }
      }

      await userDoc.update({'cart': currentCart});

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text("Cart updated successfully! 🛒"),
          backgroundColor: AppColors.brown));

      if (controller != null) {
        controller!.jumpToTab(2);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not update your cart")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text("Order History",
            style: TextStyle(
                color: AppColors.brown,
                fontWeight: FontWeight.bold,
                fontSize: 22)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.brown));
          }

          if (snapshot.hasError)
            return const Center(child: Text("Error loading data"));

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("You haven't placed any orders yet!",
                  style: TextStyle(color: AppColors.navInactive, fontSize: 16)),
            );
          }

          var orders = snapshot.data!.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .toList();

          orders.sort((a, b) {
            var dateA = a['orderDate'] ?? "";
            var dateB = b['orderDate'] ?? "";
            return dateB.toString().compareTo(dateA.toString());
          });

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 15.0),
                child: _buildOrderCard(context, orders[index]),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Map<String, dynamic> order) {
    String date = "Unknown Date";
    if (order['orderDate'] != null) {
      date = order['orderDate'].toString().split('T')[0];
    }

    List items = order['items'] as List? ?? [];

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              spreadRadius: 1)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(date,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.grey)),
              Text("${(order['totalPrice'] ?? 0.0).toStringAsFixed(2)} JOD",
                  style: const TextStyle(
                      color: AppColors.brown,
                      fontWeight: FontWeight.bold,
                      fontSize: 18)),
            ],
          ),
          const Divider(height: 20),
          ...items.map((item) {
            var q = item['qty'] ?? item['quantity'] ?? 1;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text("$q x ${item['name'] ?? 'Unknown Item'}",
                  style: const TextStyle(fontSize: 15, color: Colors.black87)),
            );
          }),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                    color: AppColors.bg,
                    borderRadius: BorderRadius.circular(10)),
                child: Text(order['status'] ?? "Delivered",
                    style: const TextStyle(
                        color: AppColors.brown,
                        fontSize: 12,
                        fontWeight: FontWeight.bold)),
              ),
              ElevatedButton.icon(
                onPressed: () => _reorderItems(context, items),
                icon:
                    const Icon(Icons.refresh, size: 18, color: AppColors.brown),
                label: const Text("Reorder",
                    style: TextStyle(
                        color: AppColors.brown, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orderBtn,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
