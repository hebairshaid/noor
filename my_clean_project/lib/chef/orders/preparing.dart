import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';

class PreparingOrdersScreen extends StatelessWidget {
  const PreparingOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chefBackgroundColor,
      appBar: AppBar(
        title: const Text("In Preparation", style: TextStyle(color: AppColors.brown, fontWeight: FontWeight.bold)),
        centerTitle: true, backgroundColor: Colors.transparent, elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('status', isEqualTo: 'Preparing') // تظهر هنا لما نكبس Start
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          var orders = snapshot.data!.docs;
          if (orders.isEmpty) return const Center(child: Text("No orders being prepared"));

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              var order = orders[index].data() as Map<String, dynamic>;
              var docId = orders[index].id;

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                color: AppColors.chefBtnBackgroundColor,
                child: ExpansionTile(
                  title: Text("Order #${order['orderId']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text("Status: Cooking...", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ...(order['items'] as List).map((item) => Text("- ${item['quantity']}x ${item['name']}")),
                          const Divider(),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(double.infinity, 45), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                            onPressed: () => FirebaseFirestore.instance.collection('orders').doc(docId).update({'status': 'Delivering'}),
                            child: const Text("Mark as Done", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          )
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}