import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ItemCard extends StatelessWidget {
  final String itemNm;
  final double price;
  final String mnfct;
  final String? image;
  final VoidCallback? onTap;

  const ItemCard({
    super.key,
    this.onTap,
    required this.itemNm,
    this.price = 0.0,
    this.image,
    this.mnfct = '-',
  });

  String formatCurrency(num amount) {
    final formatter = NumberFormat.decimalPattern('ko_KR');
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final formattedPrice = formatCurrency(price);

    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: Colors.white,
        elevation: 1.3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 이미지 + 좋아요 + 수량 컨트롤러
            Expanded(
              child: CachedNetworkImage(
                width: double.infinity, // 부모의 가로 최대
                height: double.infinity, // 부모의 세로 최대
                imageUrl: image ?? '',
                fit: BoxFit.cover,
                placeholder: (_, __) =>
                    const Center(child: CircularProgressIndicator()),
                errorWidget: (_, __, ___) => Container(
                  width: double.infinity, // 부모의 가로 최대
                  height: double.infinity, // 부모의 세로 최대
                  color: Colors.grey[200],
                  child: const Center(
                    child: Icon(
                      Icons.broken_image,
                      size: 48,
                      color: Colors.black38,
                    ),
                  ),
                ),
              ),
            ),
            // 상품 정보
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    itemNm,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    mnfct,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$formattedPrice원',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
