import 'package:flutter/material.dart';
import 'package:matbakhi/classes/colors.dart';

class ProductCard extends StatelessWidget {
  final List<String> images;
  final String title;
  final String price;
  final String description;
  final VoidCallback onEdit;
  final Function(int)? onDeleteImage;
  final VoidCallback? onAddImage;

  const ProductCard({
    super.key,
    required this.images,
    required this.title,
    required this.price,
    required this.description,
    required this.onEdit,
    this.onDeleteImage,
    this.onAddImage,
  });

  void _showDetailsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.zero,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 250,
              child: images.isEmpty && onAddImage == null
                  ? const Center(child: Text("No images available"))
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: images.length + (onAddImage != null ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (onAddImage != null && index == images.length) {
                          return GestureDetector(
                            onTap: onAddImage,
                            child: Container(
                              width: 140,
                              margin: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(Icons.add_a_photo, size: 40),
                            ),
                          );
                        }
                        return Stack(
                          children: [
                            Container(
                              width: MediaQuery.of(context).size.width * 0.7,
                              margin: const EdgeInsets.all(8),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: Image.network(
                                  images[index],
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(Icons.broken_image, size: 100),
                                ),
                              ),
                            ),
                            if (onDeleteImage != null)
                              Positioned(
                                top: 15,
                                left: 15,
                                child: CircleAvatar(
                                  backgroundColor: Colors.red.withOpacity(0.8),
                                  radius: 15,
                                  child: IconButton(
                                    padding: EdgeInsets.zero,
                                    icon: const Icon(Icons.close,
                                        size: 18, color: Colors.white),
                                    onPressed: () {
                                      Navigator.pop(context);
                                      onDeleteImage!(index);
                                    },
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textcolor)),
                  const SizedBox(height: 10),
                  Text(price,
                      style: TextStyle(
                          fontSize: 18,
                          color: AppColors.brown,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 15),
                  Text(description,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool hasImage = images.isNotEmpty;
    String firstImage = hasImage ? images[0] : "";

    return GestureDetector(
      onTap: () => _showDetailsDialog(context),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.1,
                  child: ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(15)),
                    child: !hasImage
                        ? Container(
                            color: Colors.grey[100],
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.image_not_supported,
                                    color: Colors.grey, size: 40),
                                Text("No Image",
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                          )
                        : firstImage.startsWith('http')
                            ? Image.network(firstImage, fit: BoxFit.cover)
                            : Image.asset(firstImage, fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  top: 5,
                  right: 5,
                  child: CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.9),
                    radius: 16,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon:
                          const Icon(Icons.edit, size: 16, color: Colors.blue),
                      onPressed: onEdit,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textcolor)),
                    const SizedBox(height: 2),
                    Text(price,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brown)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
