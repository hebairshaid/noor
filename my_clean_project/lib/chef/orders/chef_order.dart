import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'dart:async';

class ChefOrdersScreen extends StatefulWidget {
  const ChefOrdersScreen({super.key});

  @override
  State<ChefOrdersScreen> createState() => _ChefOrdersScreenState();
}

class _ChefOrdersScreenState extends State<ChefOrdersScreen> {
  int? _lastOrderCount;
  StreamSubscription? _orderSubscription;

  @override
  void initState() {
    super.initState();
    _setupOrderListener();
  }

  void _setupOrderListener() {
    DateTime now = DateTime.now();

    _orderSubscription = FirebaseFirestore.instance
        .collection('orders')
        .where('status', isEqualTo: 'Placed')
        .snapshots()
        .listen((snapshot) {
      for (var change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          var data = change.doc.data() as Map<String, dynamic>;
          Timestamp? timestamp = data['timestamp'] as Timestamp?;

          if (timestamp != null) {
            if (timestamp.toDate().isAfter(now)) {
              _showNewOrderNotification();
            }
          }
        }
      }
    });
  }

  void _showNewOrderNotification() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.restaurant_menu, color: Colors.white),
            SizedBox(width: 10),
            Text("New Order Received!"),
          ],
        ),
        backgroundColor: AppColors.brown,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  @override
  void dispose() {
    _orderSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chefBackgroundColor,
      appBar: AppBar(
        title: const Text("New Orders",
            style:
                TextStyle(fontWeight: FontWeight.bold, color: AppColors.brown)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('status', isEqualTo: 'Placed')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.brown));
          }
          var orders = snapshot.data!.docs;
          if (orders.isEmpty) {
            return const Center(
                child: Text("No new orders",
                    style: TextStyle(color: Colors.grey)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              var order = orders[index].data() as Map<String, dynamic>;
              var docId = orders[index].id;

              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05), blurRadius: 10)
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                          color: AppColors.brown.withOpacity(0.1),
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(25))),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("#${order['orderId'] ?? docId.substring(0, 5)}",
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.brown)),
                          const Text("New",
                              style: TextStyle(
                                  color: AppColors.brown,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Icon(Icons.person_outline,
                                size: 16, color: Colors.blueGrey),
                            const SizedBox(width: 8),
                            Text(order['username'] ?? "No Name",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold))
                          ]),
                          const SizedBox(height: 5),
                          Row(children: [
                            const Icon(Icons.phone,
                                size: 16, color: Colors.blueGrey),
                            const SizedBox(width: 8),
                            Text(order['userPhone'] ?? "No Phone")
                          ]),
                          const SizedBox(height: 5),
                          Row(children: [
                            const Icon(Icons.location_on,
                                size: 16, color: Colors.redAccent),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text(order['address'] ?? "No Address",
                                    style: const TextStyle(
                                        fontSize: 13, color: Colors.grey)))
                          ]),
                          const Divider(height: 30),
                          const Text("Items:",
                              style: TextStyle(fontWeight: FontWeight.w900)),
                          ...(order['items'] as List).map((item) =>
                              Text("• ${item['quantity']}x ${item['name']}")),
                          const Divider(height: 30),
                          Row(
                            children: [
                              Expanded(
                                  child: _actionBtn(
                                      "Decline",
                                      Colors.redAccent,
                                      Icons.delete_outline,
                                      () => _deleteOrder(context, docId))),
                              const SizedBox(width: 10),
                              Expanded(
                                  child: _actionBtn(
                                      "Start",
                                      Colors.orange,
                                      Icons.play_arrow,
                                      () => _updateStatus(docId, "Preparing"))),
                            ],
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _actionBtn(
      String label, Color color, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: color.withOpacity(0.5))),
        child: Column(children: [
          Icon(icon, color: color, size: 20),
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.bold))
        ]),
      ),
    );
  }

  void _updateStatus(String id, String status) => FirebaseFirestore.instance
      .collection('orders')
      .doc(id)
      .update({'status': status});

  void _deleteOrder(BuildContext context, String id) =>
      FirebaseFirestore.instance.collection('orders').doc(id).delete();
}
