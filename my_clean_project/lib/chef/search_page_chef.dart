import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:matbakhi/classes/colors.dart';
import 'package:matbakhi/utils/responsive_size_helper.dart';
import 'package:matbakhi/widgets/product_card2.dart';

class ChefSearchPage extends StatefulWidget {
  const ChefSearchPage({super.key});

  @override
  State<ChefSearchPage> createState() => _ChefSearchPageState();
}

class _ChefSearchPageState extends State<ChefSearchPage> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _query = '';
  List<Map<String, dynamic>> _history = [];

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
    final String? historyString = prefs.getString('product_search_history');
    setState(() {
      if (historyString != null) {
        _history = List<Map<String, dynamic>>.from(json.decode(historyString));
      }
    });
  }

  Future<void> _saveSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('product_search_history', json.encode(_history));
  }

  void _addToHistory(Map<String, dynamic> item) {
    setState(() {
      _history
          .removeWhere((element) => element['item_name'] == item['item_name']);
      _history.insert(0, item);
      if (_history.length > 5) _history.removeLast();
    });
    _saveSearchHistory();
  }

  void _deleteHistoryItem(int index) {
    setState(() {
      _history.removeAt(index);
    });
    _saveSearchHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chefBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(context),
            Expanded(
              child: _query.isEmpty
                  ? _buildHistorySection(context)
                  : _buildFirestoreResults(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFirestoreResults(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collectionGroup('food').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        List<Map<String, dynamic>> allItems = [];
        if (snapshot.hasData) {
          for (var doc in snapshot.data!.docs) {
            var data = doc.data() as Map<String, dynamic>;
            data.forEach((key, value) {
              if (value is Map && value['item_name'] != null) {
                if (value['item_name']
                    .toString()
                    .toLowerCase()
                    .contains(_query.toLowerCase())) {
                  allItems.add(Map<String, dynamic>.from(value));
                }
              }
            });
          }
        }

        if (allItems.isEmpty) return _buildNoResults();

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.75,
          ),
          itemCount: allItems.length,
          itemBuilder: (context, index) {
            var item = allItems[index];
            return ProductCard(
              images: List<String>.from(item['images'] ?? []),
              title: item['item_name'] ?? "",
              price: item['price'] ?? "",
              description: item['description'] ?? "",
              onEdit: () => _addToHistory(item),
            );
          },
        );
      },
    );
  }

  Widget _buildHistorySection(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: responsiveWidth(context, 16),
        vertical: responsiveHeight(context, 8),
      ),
      children: [
        if (_history.isNotEmpty) _buildSectionTitle('Searched before'),
        ..._history.asMap().entries.map((entry) {
          int index = entry.key;
          var item = entry.value;
          return ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.history, color: AppColors.textcolor),
            title: Text(item['item_name'] ?? '',
                style: TextStyle(
                    color: AppColors.textcolor, fontWeight: FontWeight.w500)),
            trailing: IconButton(
              icon: Icon(Icons.close,
                  size: 18, color: AppColors.textcolor.withOpacity(0.5)),
              onPressed: () => _deleteHistoryItem(index),
            ),
            onTap: () => setState(() {
              _query = item['item_name'];
              _controller.text = item['item_name'];
            }),
          );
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
            child: Icon(Icons.arrow_back_ios,
                color: AppColors.textcolor, size: 20),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.chefBackgroundColor,
                border: Border.all(color: const Color(0xFF3D1805)),
                borderRadius: BorderRadius.circular(50.0),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, size: 20, color: AppColors.textcolor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      style: const TextStyle(
                          color: Color(0xFF3D1805),
                          fontSize: 14,
                          fontWeight: FontWeight.bold),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Search for meals...',
                        hintStyle: TextStyle(color: Color(0x963D1805)),
                        isDense: true,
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
                          size: 18, color: AppColors.textcolor),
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
      child: Text(title,
          style: TextStyle(
              color: AppColors.textcolor,
              fontSize: 16,
              fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildNoResults() => Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Text('No product found for "$_query"',
              style: const TextStyle(color: Color(0x963D1805), fontSize: 14)),
        ),
      );
}
