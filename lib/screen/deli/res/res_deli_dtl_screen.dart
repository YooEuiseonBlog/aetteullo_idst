import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:aetteullo_idst/service/deli_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/image/custom_cached_network_image.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';

class ResDeliDtlScreen extends StatefulWidget {
  final Map<String, dynamic> deliMap;
  const ResDeliDtlScreen({super.key, required this.deliMap});

  @override
  State<ResDeliDtlScreen> createState() => _ResDeliDtlScreenState();
}

class _ResDeliDtlScreenState extends State<ResDeliDtlScreen> {
  bool _isLoading = false;
  final DeliService _deliService = DeliService();
  late List<Map<String, dynamic>> _items;

  @override
  void initState() {
    super.initState();
    _items = List.from(
      (widget.deliMap['items'] as List<dynamic>).cast<Map<String, dynamic>>(),
    );
  }

  Future<void> _submitFix({
    required String deliCd,
    required String partnerCd,
    int? whCd,
    required Map<String, dynamic> item,
  }) async {
    if (_isLoading) return;
    _isLoading = true;
    try {
      item['fixQty'] = item['deliQty'];
      await _deliService.submitFix(
        deliCd: deliCd,
        partnerCd: partnerCd,
        whCd: whCd,
        item: item,
      );
      setState(() {
        item['fixYn'] = 'Y';
        item['rtnQty'] = item['deliQty'] - item['fixQty'];
      });
    } catch (e) {
      debugPrint('error 발생: $e');
      setState(() {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('확정 중에 에러가 발생하였습니다.')));
      });
    } finally {
      _isLoading = false;
    }
  }

  Future<void> _showRtnDialog({required Map<String, dynamic> item}) async {
    final rtnQtyCtrl = TextEditingController();
    final deliCd = widget.deliMap['deliCd'] as String;
    final partnerCd = widget.deliMap['partnerCd'] as String;
    // 필요하다면 whCd도 꺼내서 넘겨주세요:
    final whCd = widget.deliMap['whCd'] as int?;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('반품 수량 입력'),
          content: TextField(
            controller: rtnQtyCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: '반품 수량',
              hintText: '숫자만 입력',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // 취소
              },
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: () async {
                final input = rtnQtyCtrl.text.trim();
                if (input.isEmpty) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(const SnackBar(content: Text('수량을 입력해주세요.')));
                  return;
                }
                final qty = int.tryParse(input);
                if (qty == null || qty <= 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('올바른 수량을 입력해주세요.')),
                  );
                  return;
                }
                // DeliQty 보다 크면 에러
                final deliQty = (item['deliQty'] as num).toInt();
                if (qty > deliQty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('최대 $deliQty 까지 입력 가능합니다.')),
                  );
                  return;
                }

                Navigator.of(context).pop(); // 다이얼로그 닫고
                setState(() => _isLoading = true);
                try {
                  item['rtnQty'] = qty.toDouble();
                  item['fixQty'] = deliQty.toDouble() - qty.toDouble();
                  await _submitRtn(
                    deliCd: deliCd,
                    partnerCd: partnerCd,
                    whCd: whCd,
                    item: item,
                  );
                  setState(() {
                    item['fixYn'] = 'Y';
                  });
                } catch (e) {
                  setState(() {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('반품 처리 중 오류가 발생했습니다.')),
                    );
                  });
                } finally {
                  setState(() => _isLoading = false);
                }
              },
              child: const Text('확인'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _submitRtn({
    required String deliCd,
    required String partnerCd,
    int? whCd,
    required Map<String, dynamic> item,
  }) async {
    await _deliService.submitRtn(
      deliCd: deliCd,
      partnerCd: partnerCd,
      whCd: whCd,
      item: item,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const MobileAppBar(
        title: Text(
          '배송 정보',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        showSearch: false,
        showBasket: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            _buildExtentSection(
              title: '배송정보',
              isExpanded: true,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('배송코드'),
                    Text(
                      widget.deliMap['deliCd'] as String? ?? '-',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('배송업체명'),
                    Text(widget.deliMap['deliComNm'] as String? ?? '-'),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('배송 담당자'),
                    Text(widget.deliMap['mngrNm'] as String? ?? '-'),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('연락처'),
                    Text(
                      formatPhone(widget.deliMap['mngrPhone'] as String? ?? ''),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('배송일'),
                    Text(
                      formatYyyyMMdd(widget.deliMap['deliDate'] ?? '-', '-'),
                      style: const TextStyle(color: Colors.black),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('도착 예정일'),
                    Text(
                      formatYyyyMMdd(widget.deliMap['endPlanDate'] ?? '-', '-'),
                      style: const TextStyle(color: Colors.black),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('도착 예정시간'),
                    Text(
                      formatTime4(
                        widget.deliMap['endPlanTime'] as String? ?? '',
                      ),
                      style: const TextStyle(color: Colors.black),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('배송구분'),
                    Text(
                      widget.deliMap['deliDivNm'] as String? ?? '-',
                      style: TextStyle(
                        color: widget.deliMap['deliDiv'] == '1'
                            ? Colors.red
                            : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('배송상태'),
                    Text(
                      widget.deliMap['statNm'] as String? ?? '-',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            /// [품목정보 섹션]
            _buildExtentSection(
              title: '품목정보',
              isExpanded: true,
              children: [
                // ListView.separated 하나를 자식으로 넣습니다.
                ListView.separated(
                  // 높이를 자식들 크기에 맞춰 줄이고,
                  shrinkWrap: true,
                  // 내부에서 스크롤 안 되게 막고,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    return _buildItemCard(item: item);
                  },
                  separatorBuilder: (context, index) => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(
                      color: Colors.grey, // 구분선 색
                      thickness: 1, // 선 굵기
                      height: 1, // 선 자체가 차지하는 높이
                      indent: 12, // 좌측 여백
                      endIndent: 12, // 우측 여백
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }

  Widget _buildItemCard({required Map<String, dynamic> item}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${item['itemNm']}(${item['unitNm']})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              if (item['fixYn'] == 'Y')
                Row(
                  children: [
                    Chip(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      label: Text('확정 ${(item['fixQty'] as double).toInt()}'),
                      backgroundColor: Colors.green,
                      labelStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      elevation: 0,
                      side: BorderSide.none,
                    ),
                    const SizedBox(width: 5),
                    Chip(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      label: Text('반품 ${(item['rtnQty'] as double).toInt()}'),
                      backgroundColor: Colors.red,
                      labelStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      elevation: 0,
                      side: BorderSide.none,
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomCachedNetworkImage(
                width: 100,
                height: 100,
                fit: BoxFit.fill,
                imageUrl: item['image1'],
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '배송 수량',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${(item['deliQty'] as double).toInt()}개',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('제조사'),
                          Text(item['mnfct'] ?? '-'),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('제조국'),
                          Text((item['origin'] as String? ?? '-')),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (widget.deliMap['stat'] == '3' && item['fixYn'] == 'N') ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Flexible(
                  fit: FlexFit.tight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.green,
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: () => _submitFix(
                      deliCd: widget.deliMap['deliCd'],
                      partnerCd: widget.deliMap['industCd'],
                      item: item,
                    ),
                    child: const Text('확정'),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  fit: FlexFit.tight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      foregroundColor: Colors.white,
                      backgroundColor: Colors.red,
                      textStyle: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: () => _showRtnDialog(item: item),
                    child: const Text('반품'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// 공통 Card + ExpansionTile 빌더
  Widget _buildExtentSection({
    required String title,
    required bool isExpanded,
    ValueChanged<bool>? onExpansionChanged,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.withValues(alpha: 0.5), width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias, // 또는 Clip.hardEdge
      child: Theme(
        // Divider나 아이콘 색상 등을 세부 조정하기 위해 사용
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent, // 섹션 구분선 제거
        ),
        child: ExpansionTile(
          // 카드 상단(타이틀) 패딩
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          tilePadding: const EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 5,
          ),
          // 자식 위젯(children) 패딩
          childrenPadding: const EdgeInsets.symmetric(
            horizontal: 20.0,
            vertical: 5,
          ),
          // 펼쳐졌을 때 배경색
          backgroundColor: Colors.white,
          // 접혀있을 때 배경색
          collapsedBackgroundColor: Colors.white,
          // 펼쳐졌을 때 아이콘 색상
          iconColor: Colors.grey.withValues(alpha: 0.7),
          // 접혀있을 때 아이콘 색상
          collapsedIconColor: Colors.grey.withValues(alpha: 0.7),
          title: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          initiallyExpanded: isExpanded,
          onExpansionChanged: onExpansionChanged,
          expandedAlignment: Alignment.topLeft,
          children: children,
        ),
      ),
    );
  }
}
