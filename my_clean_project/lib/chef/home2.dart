import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/chef/orders/add_items.dart';
import 'package:matbakhi/chef/welcome_chef.dart';
import 'package:matbakhi/widgets/product_card2.dart';

class Home2 extends StatelessWidget {
  const Home2({super.key});

  void showEditDialog(
      BuildContext context, Map<String, dynamic> item, String uid) {
    TextEditingController nameEdit =
        TextEditingController(text: item['item_name']);

    TextEditingController priceEdit =
        TextEditingController(text: item['old_price'] ?? "");

    TextEditingController discountEdit =
        TextEditingController(text: item['discount_percentage']?.toString() ?? "0");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Manage Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameEdit,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: priceEdit,
              decoration: const InputDecoration(labelText: "Old Price"),
              keyboardType: TextInputType.number,
            ),
            TextField(
              controller: discountEdit,
              decoration: const InputDecoration(labelText: "Discount %"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              final docRef =
                  FirebaseFirestore.instance.collection('chef').doc(uid);

              final doc = await docRef.get();
              List items = List.from(doc['items'] ?? []);

              items.removeWhere(
                  (element) => element['item_name'] == item['item_name']);

              WriteBatch batch = FirebaseFirestore.instance.batch();

              batch.update(docRef, {'items': items});

              batch.update(
                FirebaseFirestore.instance
                    .collection('food')
                    .doc(item['category']),
                {item['item_name']: FieldValue.delete()},
              );

              await batch.commit();
            },
            child: const Text("Delete",
                style: TextStyle(color: Colors.red)),
          ),

          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              // ✅ FIX: remove "JOD" and letters before parsing
              double oldPrice = double.tryParse(
                    priceEdit.text
                        .toString()
                        .replaceAll(RegExp(r'[^0-9.]'), ''),
                  ) ??
                  0;

              double discount = double.tryParse(
                    discountEdit.text
                        .toString()
                        .replaceAll(RegExp(r'[^0-9.]'), ''),
                  ) ??
                  0;

              double newPrice =
                  oldPrice - (oldPrice * discount / 100);

              Map<String, dynamic> updatedItem = Map.from(item);

              updatedItem['item_name'] = nameEdit.text;
              updatedItem['old_price'] = "$oldPrice JOD";
              updatedItem['discount_percentage'] = discount;
              updatedItem['new_price'] =
                  "${newPrice.toStringAsFixed(2)} JOD";

              WriteBatch batch = FirebaseFirestore.instance.batch();

              batch.update(
                FirebaseFirestore.instance.collection('chef').doc(uid),
                {'items': FieldValue.arrayRemove([item])},
              );

              batch.update(
                FirebaseFirestore.instance.collection('chef').doc(uid),
                {'items': FieldValue.arrayUnion([updatedItem])},
              );

              batch.update(
                FirebaseFirestore.instance
                    .collection('food')
                    .doc(item['category']),
                {item['item_name']: FieldValue.delete()},
              );

              batch.update(
                FirebaseFirestore.instance
                    .collection('food')
                    .doc(item['category']),
                {nameEdit.text: updatedItem},
              );

              await batch.commit();
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String uid = FirebaseAuth.instance.currentUser?.uid ?? "";

    return Scaffold(
      backgroundColor: AppColors.chefBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ChefWelcome(),
              const SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'My items',
                    style: TextStyle(
                      color: AppColors.textcolor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddItemScreen(),
                      ),
                    ),
                    child: const Text("Add Item"),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Expanded(
                child: StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('chef')
                      .doc(uid)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    List items = snapshot.data!.get('items') ?? [];

                    if (items.isEmpty) {
                      return const Center(
                        child: Text("Start adding items!"),
                      );
                    }

                    return GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.62,
                      ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        var item = items[index];

                        List<String> images =
                            List<String>.from(item['images'] ?? []);

                        return ProductCard(
                          images: images,
                          title: item['item_name'] ?? "",
                          price:
                              "Old: ${item['old_price'] ?? item['price']}\n"
                              "Discount: ${item['discount_percentage'] ?? 0}%\n"
                              "Now: ${item['new_price'] ?? item['price']}",
                          description: item['description'] ?? "",
                          onEdit: () => showEditDialog(context, item, uid),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}