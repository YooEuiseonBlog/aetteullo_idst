import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';

class ItemDtlScreen extends StatefulWidget {
  final String itemNm;
  final double price;
  final String unitNm;
  final String origin;
  final String mnfct;
  final String mainCtgry;
  final String midCtgry;
  final String subCtgry;
  final List<String?> images; // null 또는 빈 문자열 허용

  const ItemDtlScreen({
    super.key,
    required this.itemNm,
    required this.price,
    required this.unitNm,
    required this.origin,
    required this.mnfct,
    required this.mainCtgry,
    required this.midCtgry,
    required this.subCtgry,
    required this.images,
  });

  @override
  State<ItemDtlScreen> createState() => _ItemDtlScreenState();
}

class _ItemDtlScreenState extends State<ItemDtlScreen> {
  int _selectedImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final validImages = widget.images
        .where((url) => url != null && url.isNotEmpty)
        .cast<String>()
        .toList();

    final formattedPrice = formatCurrency(widget.price);
    final categoryPath = [
      widget.mainCtgry,
      widget.midCtgry,
      widget.subCtgry,
    ].where((c) => c.isNotEmpty).join(' / ');

    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      appBar: const MobileAppBar(
        title: Text(
          '품목 정보',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        showNotification: false,
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
      body: Column(
        children: [
          // 이미지 영역
          if (validImages.isNotEmpty)
            SizedBox(
              height: 350,
              child: Stack(
                children: [
                  // 메인 이미지
                  Positioned.fill(
                    child: Image.network(
                      validImages[_selectedImageIndex],
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Center(child: Icon(Icons.broken_image)),
                    ),
                  ),
                  // 썸네일 행 (2장 이상일 때만)
                  if (validImages.length > 1)
                    Positioned(
                      bottom: 8,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(validImages.length, (i) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedImageIndex = i;
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: i == _selectedImageIndex
                                      ? Colors.green
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Image.network(
                                validImages[i],
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.broken_image),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),

          // 상세 정보
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: Offset(0, -1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 제목
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.itemNm,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // 가격
                      Text(
                        '$formattedPrice 원',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(),
                  const SizedBox(height: 10),
                  _infoRow('원산지', widget.origin),
                  const SizedBox(height: 4),
                  _infoRow('제조사', widget.mnfct),
                  const SizedBox(height: 8),
                  _infoRow('카테고리', categoryPath),
                  const SizedBox(height: 4),
                  _infoRow('단위', widget.unitNm),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Row _infoRow(String label, String value) {
    return Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
        Expanded(
          flex: 2,
          child: Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
