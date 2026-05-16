import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/widgets/navigation.dart';
import '../classes/colors.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final double total;

  const CheckoutScreen({super.key, required this.items, required this.total});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late List<Map<String, dynamic>> _orderItems;
  late double _basketTotal;
  final TextEditingController _noteController = TextEditingController();

  String _currentAddress = "Loading...";
  String _currentPhone = "";
  String userName = "";
  bool _isLoading = false;
  final double _deliveryFee = 2.0;

  String get uid => FirebaseAuth.instance.currentUser!.uid;
  String get userEmail => FirebaseAuth.instance.currentUser!.email ?? "";

  @override
  void initState() {
    super.initState();
    _orderItems =
        List.from(widget.items.map((item) => Map<String, dynamic>.from(item)));
    _basketTotal = widget.total;
    _loadUserData();
  }

  void _loadUserData() async {
    var userDoc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (userDoc.exists) {
      setState(() {
        _currentAddress = userDoc.data()?['location'] ?? "No address found";
        _currentPhone = userDoc.data()?['phone'] ?? "";
        userName = userDoc.data()?['username'] ?? "";
      });
    }
  }

  void _confirmOrder() async {
    if (_orderItems.isEmpty || _isLoading) return;
    setState(() => _isLoading = true);

    try {
      WriteBatch batch = FirebaseFirestore.instance.batch();
      DocumentReference orderRef =
          FirebaseFirestore.instance.collection('orders').doc();

      String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      String shortId = "ORD-${timestamp.substring(timestamp.length - 5)}";

      Map<String, dynamic> orderData = {
        'userId': uid,
        'userEmail': userEmail,
        'userPhone': _currentPhone,
        'orderId': shortId,
        'timestamp': FieldValue.serverTimestamp(),
        'orderDate': DateTime.now().toIso8601String(),
        'totalPrice': _basketTotal + _deliveryFee,
        'items': _orderItems,
        'address': _currentAddress,
        'username': userName,
        'note': _noteController.text,
        'status': 'Placed'
      };

      batch.set(orderRef, orderData);
      DocumentReference userRef =
          FirebaseFirestore.instance.collection('users').doc(uid);
      batch.update(userRef, {'cart': []});

      await batch.commit();
      if (!mounted) return;

      setState(() => _isLoading = false);
      _showSuccessDialog(shortId);
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Error placing order.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF9F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text("Checkout",
            style:
                TextStyle(color: AppColors.brown, fontWeight: FontWeight.w900)),
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: AppColors.brown),
            onPressed: () => Navigator.pop(context)),
      ),
      body: _orderItems.isEmpty
          ? const Center(child: Text("Your cart is empty"))
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle("Delivery Address"),
                        _buildAddressCard(),
                        const SizedBox(height: 30),
                        _buildSectionTitle("Order Summary"),
                        const SizedBox(height: 10),
                        ..._orderItems
                            .map((item) => _buildModernItemTile(item)),
                        const SizedBox(height: 30),
                        _buildSectionTitle("Special Note"),
                        _buildNoteField(),
                        const SizedBox(height: 30),
                        _buildPaymentSummary(),
                      ],
                    ),
                  ),
                ),
                _buildPlaceOrderButton(),
              ],
            ),
    );
  }

  Widget _buildAddressCard() {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          const Icon(Icons.location_on, color: AppColors.brown),
          const SizedBox(width: 15),
          Expanded(
              child: Text(_currentAddress,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) => Text(title,
      style: const TextStyle(
          fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.brown));

  Widget _buildNoteField() {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: TextField(
        controller: _noteController,
        maxLines: 2,
        decoration: const InputDecoration(
            hintText: "E.g. No onions...",
            contentPadding: EdgeInsets.all(15),
            border: InputBorder.none),
      ),
    );
  }

  Widget _buildPaymentSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          _summaryRow(
              "Basket Subtotal", "${_basketTotal.toStringAsFixed(2)} JOD"),
          _summaryRow("Delivery Fee", "${_deliveryFee.toStringAsFixed(2)} JOD"),
          const Divider(),
          _summaryRow("Total Amount",
              "${(_basketTotal + _deliveryFee).toStringAsFixed(2)} JOD",
              isBold: true),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String val, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label,
            style: TextStyle(
                fontSize: 16,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(val,
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isBold ? AppColors.brown : Colors.black)),
      ]),
    );
  }

  Widget _buildPlaceOrderButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 30),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brown,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18))),
                onPressed: _confirmOrder,
                child: const Text("Place Order",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
              ),
            ),
    );
  }

  Widget _buildModernItemTile(Map<String, dynamic> item) {
    double price = (item['price'] as num? ?? 0.0).toDouble();
    int qty = (item['quantity'] as num? ?? 1).toInt();

    return ListTile(
      title: Text(item['name'] ?? "Unknown",
          style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text("$qty x ${price.toStringAsFixed(2)} JOD"),
      trailing: Text("${(price * qty).toStringAsFixed(2)} JOD",
          style: const TextStyle(
              color: AppColors.brown, fontWeight: FontWeight.bold)),
    );
  }

  void _showSuccessDialog(String id) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Order Placed!",
            style:
                TextStyle(fontWeight: FontWeight.bold, color: AppColors.brown)),
        content: Text("Your Order ID: $id"),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brown,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) => Navigation(
                    userName: userName,
                    location: _currentAddress,
                    userEmail: userEmail,
                    userPhone: _currentPhone,
                  ),
                ),
                (route) => false,
              );
            },
            child:
                const Text("Go to Home", style: TextStyle(color: Colors.white)),
          )
        ],
      ),
    );
  }
}
