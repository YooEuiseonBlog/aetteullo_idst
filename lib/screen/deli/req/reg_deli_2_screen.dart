import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:aetteullo_idst/screen/deli/req/deli_success_screen.dart';
import 'package:aetteullo_idst/service/deli_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class RegDeli2Screen extends StatefulWidget {
  final Map<String, dynamic> deliHMap;
  const RegDeli2Screen({super.key, required this.deliHMap});

  @override
  State<RegDeli2Screen> createState() => _RegDeli2ScreenState();
}

class _RegDeli2ScreenState extends State<RegDeli2Screen> {
  List<Map<String, dynamic>> _outWhList = [];
  final DeliService _deliService = DeliService();
  bool get _hasSelection => _outWhList.any((item) => item['selected'] as bool);
  List<Map<String, dynamic>> get _selectedItems =>
      _outWhList.where((owh) => owh['selected'] as bool).toList();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadOutWhList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadOutWhList() async {
    final rawOutWhList = await _deliService.selectOutWhList(
      partnerCd: widget.deliHMap['partnerCd'],
    );

    setState(() {
      _outWhList = rawOutWhList.map((e) => {...e, 'selected': false}).toList();
    });
  }

  Future<void> _saveDeliData() async {
    try {
      if (_isLoading) return;
      setState(() {
        _isLoading = true;
      });

      if (_selectedItems.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('배송할 출고품목을 선택해주세요.')));
      } else {
        await _deliService.insertDeli(
          deliHMap: widget.deliHMap,
          items: _selectedItems,
        );
        setState(() {
          _outWhList.removeWhere((item) => item['selected'] as bool);
          Navigator.pop(context);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const DeliSuccessScreen()),
          );
        });
      }
    } on DioException catch (e) {
      debugPrint('_saveDeliData ex: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('배송 등록 중 에러가 발생하였습니다.')));
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _clearSelection() {
    for (var item in _outWhList) {
      item['selected'] = false;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const MobileAppBar(title: '출고 품목 등록', showNotification: false),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Spacer(),
                InkWell(
                  onTap: _clearSelection,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
                    child: Icon(Icons.refresh),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.only(
                  bottom: _hasSelection ? 80 : 0, // bottomSheet 높이만큼 패딩
                ),
                itemCount: _outWhList.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // 2열
                  crossAxisSpacing: 8, // 열 간격
                  mainAxisSpacing: 8, // 행 간격
                  childAspectRatio: 0.80, // 너비/높이 비율
                ),
                itemBuilder: (context, index) {
                  final item = _outWhList[index];
                  return CheckOutItemCard(
                    isSelected: item['selected'],
                    itemNm: item['itemNm'],
                    unitNm: item['unitNm'],
                    whNm: item['whNm'],
                    outDate: formatYyyyMMdd(item['outDate'], '-'),
                    outQty: (item['outQty'] as num?)?.toInt() ?? 0,
                    imageUrl: item['image1'],
                    onSelected: (value) {
                      setState(() {
                        item['selected'] = value;
                      });
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomSheet: _buildBottomSheet(),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }

  Widget _buildBottomSheet() {
    final selectedCount = _outWhList
        .where((item) => item['selected'] as bool)
        .length;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeIn,
      height: _hasSelection ? 80 : 0,
      child: _hasSelection
          ? Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 8),
                  Text(
                    '$selectedCount개 선택',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _saveDeliData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0CC277),
                      minimumSize: const Size(100, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      '배송 등록',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}

class CheckOutItemCard extends StatelessWidget {
  final String itemNm;
  final String unitNm;
  final String whNm;
  final String outDate;
  final int outQty;
  final String imageUrl;
  final bool isSelected; // 외부에서 전달받는 선택 상태
  final ValueChanged<bool> onSelected; // 선택 토글 시 부모에게 알리는 콜백

  const CheckOutItemCard({
    super.key,
    required this.itemNm,
    required this.unitNm,
    required this.whNm,
    required this.outQty,
    required this.imageUrl,
    required this.isSelected,
    required this.onSelected,
    required this.outDate,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onSelected(!isSelected); // 현재 상태의 반대값을 부모에 전달
      },
      child: Card(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1) Background image
            CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              placeholder: (c, url) => Container(
                color: Colors.grey[200],
                child: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              errorWidget: (c, url, e) => Container(
                color: Colors.grey[200],
                child: const Icon(Icons.broken_image, color: Colors.grey),
              ),
            ),

            // 2) Optional dark overlay for contrast
            Container(color: Colors.black26),

            Positioned(
              top: 5,
              left: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.orangeAccent,
                ),
                child: const Text(
                  '출고',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            Positioned(
              top: 5,
              right: 4,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                child: Text(
                  outDate,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // 3) Info panel at bottom
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                color: Colors.black26,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          '$itemNm($unitNm)',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          whNm,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '수량',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.normal,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '$outQty개',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // 4) 선택된 경우 체크 배지 표시
            if (isSelected)
              const Positioned(
                top: 8,
                right: 8,
                child: CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.white70,
                  child: Icon(Icons.check, size: 20, color: Colors.green),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
