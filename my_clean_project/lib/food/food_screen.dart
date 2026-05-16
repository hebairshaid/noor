import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';

class Food extends StatefulWidget {
  const Food({super.key});

  @override
  State<Food> createState() => _FoodState();
}

class _FoodState extends State<Food> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text("Food"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('food').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final categories = snapshot.data!.docs;

          if (categories.isEmpty) {
            return const Center(child: Text("No food available"));
          }

          return ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) {
              var categoryDoc = categories[index];
              var data = categoryDoc.data() as Map<String, dynamic>;

              return ExpansionTile(
                title: Text(
                  categoryDoc.id,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3D1805)),
                ),

                children: data.entries.map((entry) {
                  var item = entry.value;

                  if (item is! Map) return const SizedBox();

                  List images = item['images'] ?? [];

                  return Card(
                    margin:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: ListTile(
                      leading: images.isNotEmpty
                          ? Image.network(
                              images[0],
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            )
                          : const Icon(Icons.fastfood),

                      title: Text(entry.key),
                      subtitle: Text(item['description'] ?? ""),

                      trailing: Text(
                        "${item['price'] ?? 0} JOD",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3D1805)),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          );
        },
      ),
    );
  }
}