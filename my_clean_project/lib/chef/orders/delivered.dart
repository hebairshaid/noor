import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';

class DeliveredOrdersScreen extends StatelessWidget {
  const DeliveredOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chefBackgroundColor,
      appBar: AppBar(
        title: const Text("Delivered Orders",
            style:
                TextStyle(color: AppColors.brown, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('status', isEqualTo: 'Delivering') // تظهر هنا لما نكبس Done
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          var deliveredOrders = snapshot.data!.docs;
          if (deliveredOrders.isEmpty)
            return const Center(child: Text("No delivered orders yet"));

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: deliveredOrders.length,
            itemBuilder: (context, index) {
              var order = deliveredOrders[index].data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                color: AppColors.chefBtnBackgroundColor,
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  title: Text("Order #${order['orderId']}",
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Total: ${order['totalPrice']} JOD"),
                  trailing: const Icon(Icons.check_circle,
                      color: Colors.green, size: 30),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
