import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:matbakhi/widgets/app_text.dart';
import 'package:matbakhi/classes/colors.dart';

class TrackOrderScreen extends StatefulWidget {
  final String orderId;
  final bool notificationsEnabled;

  const TrackOrderScreen({
    super.key,
    required this.orderId,
    this.notificationsEnabled = true,
  });

  @override
  State<TrackOrderScreen> createState() => _TrackOrderScreenState();
}

class _TrackOrderScreenState extends State<TrackOrderScreen> {
  final Color customColor = const Color.fromARGB(180, 61, 24, 5);
  String? currentShownStatus;

  int _mapStatusToStep(String status) {
    switch (status) {
      case 'Placed':
        return 0;
      case 'Confirmed':
        return 1;
      case 'Preparing':
        return 2;
      case '  ':
        return 3;
      case 'Delivered':
        return 4;
      default:
        return 0;
    }
  }

  void _showNotification(String status) {
    if (widget.notificationsEnabled && status != currentShownStatus) {
      AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          channelKey: 'basic_channel',
          title: 'Order Update',
          body: 'Your order status is now: $status',
          notificationLayout: NotificationLayout.Default,
          displayOnForeground: true,
          displayOnBackground: true,
        ),
      );
      currentShownStatus = status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: customColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: CustomAppText(
          text: "Track Order",
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: customColor,
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .doc(widget.orderId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Error"));
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Order not found"));
          }

          var orderData = snapshot.data!.data() as Map<String, dynamic>;
          String statusFromFirebase = orderData['status'] ?? 'Placed';
          int currentStep = _mapStatusToStep(statusFromFirebase);

          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showNotification(statusFromFirebase);
          });

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.receipt_long, color: customColor, size: 40),
                      const SizedBox(width: 15),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomAppText(
                            text:
                                "Order ID: #${widget.orderId.substring(0, 8)}",
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                          CustomAppText(
                            text: statusFromFirebase,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: customColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // بناء الحالات بناءً على الـ Index الناتج من الدالة
                _buildStep("Order Placed", "We have received your order", true,
                    currentStep >= 0),
                _buildStep("Confirmed", "The kitchen has started", true,
                    currentStep >= 1),
                _buildStep("Preparing", "Your meal is being cooked", true,
                    currentStep >= 2),
                _buildStep("Delivering", "Rider is picking up your order", true,
                    currentStep >= 3),
                _buildStep(
                    "Delivered", "Enjoy your meal!", false, currentStep >= 4),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStep(
      String title, String subtitle, bool showLine, bool isCompleted) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: isCompleted ? customColor : Colors.grey[300],
                shape: BoxShape.circle,
              ),
              child: isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : null,
            ),
            if (showLine)
              Container(
                width: 2,
                height: 50,
                color: isCompleted ? customColor : Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: 20),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomAppText(
              text: title,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isCompleted ? customColor : Colors.grey,
            ),
            CustomAppText(
              text: subtitle,
              fontSize: 14,
              color: Colors.grey,
            ),
          ],
        ),
      ],
    );
  }
}
