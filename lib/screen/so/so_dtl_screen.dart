import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:aetteullo_idst/provider/app_state_provider.dart';
import 'package:aetteullo_idst/service/so_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/button/gradient_button.dart';
import 'package:aetteullo_idst/widget/image/custom_cached_network_image.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:aetteullo_idst/widget/section/expandable_section.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SoDtlScreen extends StatefulWidget {
  final Map<String, dynamic> soMap;

  const SoDtlScreen({super.key, required this.soMap});

  @override
  State<SoDtlScreen> createState() => _SoDtlScreenState();
}

class _SoDtlScreenState extends State<SoDtlScreen> {
  late Map<String, dynamic> _soMap;
  late List<Map<String, dynamic>> _items;
  final SoService _soService = SoService();
  bool _loading = false;
  bool _isUpdated = false;

  /// 0: 접수, 1: 수주확정, 2: 주문취소, 3: 수주거절
  Color _getColor(String stat) {
    return switch (stat) {
      '0' => Colors.grey, // 접수
      '1' => Colors.blue, // 수주확정
      '2' => Colors.orange, // 주문취소
      '3' => Colors.red, // 수주거절
      _ => Colors.black, // 그 외
    };
  }

  @override
  void initState() {
    super.initState();
    // 위젯 파라미터를 상태 변수로 복사
    _soMap = Map<String, dynamic>.from(widget.soMap);
    _items = (_soMap['items'] as List).cast<Map<String, dynamic>>();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _fixSo() async {
    if (_loading) return;
    setState(() {
      _loading = true;
    });

    try {
      await _soService.fixSo(soNo: _soMap['soNo']);
      if (mounted) {
        final soHStat = context
            .read<AppStateProvider>()
            .state
            .comCodes['soHStat'];
        if (soHStat != null) {
          final stat = soHStat.where((e) => e.key == '1').first;
          setState(() {
            _soMap['stat'] = stat.key;
            _soMap['statNm'] = stat.name;
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('수주가 확정되었습니다.')));
        }
        _isUpdated = true;
      }
    } on Exception catch (e) {
      debugPrint('_fixSo error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('수주 확정이 실패하였습니다..')));
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _rejectSo() async {
    if (_loading) return;
    setState(() {
      _loading = true;
    });

    try {
      await _soService.rejectSo(soNo: _soMap['soNo']);
      if (mounted) {
        final soHStat = context
            .read<AppStateProvider>()
            .state
            .comCodes['soHStat'];
        if (soHStat != null) {
          final stat = soHStat.where((e) => e.key == '3').first;
          setState(() {
            _soMap['stat'] = stat.key;
            _soMap['statNm'] = stat.name;
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('수주가 확정되었습니다.')));
        }
        _isUpdated = true;
      }
    } on Exception catch (e) {
      debugPrint('_rejectSo error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('수주 확정이 실패하였습니다..')));
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: MobileAppBar(
        title: '수주 정보',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop<bool>(context, _isUpdated);
          },
        ),
        showSearch: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              /// [배송정보 섹션]
              ExpandableSection(
                title: '정보',
                isExpanded: true,
                children: [
                  InfoRow(
                    label: '수주번호',
                    value: Text(
                      getOrHyphen(_soMap['soNo']),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  InfoRow(
                    label: '배송 요청일',
                    value: getOrHyphen(
                      formatYyyyMMdd(_soMap['deliRqstDate'], '-'),
                    ),
                  ),
                  InfoRow(label: '우편번호', value: getOrHyphen(_soMap['zipCd'])),
                  InfoRow(label: '주소', value: getOrHyphen(_soMap['addr'])),
                  InfoRow(label: '상세주소', value: getOrHyphen(_soMap['addrDtl'])),
                  InfoRow(
                    label: '주문일',
                    value: getOrHyphen(formatYyyyMMdd(_soMap['poDate'], '-')),
                  ),
                  InfoRow(
                    label: '상태',
                    value: Text(
                      getOrHyphen(_soMap['statNm']),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getColor(_soMap['stat']),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),

              /// [품목정보 섹션]
              ExpandableSection(
                title: '품목정보',
                isExpanded: _items.isNotEmpty,
                children: [
                  // ListView.separated 하나를 자식으로 넣습니다.
                  ListView.separated(
                    // 높이를 자식들 크기에 맞춰 줄이고,
                    shrinkWrap: true,
                    // 내부에서 스크롤 안 되게 막고,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final soNo = _soMap['soNo'];
                      final item = _items[index];
                      return _buildItemCard(soNo: soNo, item: item);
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
              const SizedBox(height: 24),
              Row(
                children: [
                  if (_soMap['stat'] == '0') ...[
                    Expanded(
                      child: GradientButton(title: '확정', onTap: _fixSo),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GradientButton(
                        mode: ButtonMode.alert,
                        title: '거절',
                        onTap: _rejectSo,
                      ),
                    ),
                  ] else ...[
                    Expanded(
                      child: GradientButton(
                        title: '뒤로가기',
                        onTap: () => Navigator.pop<bool>(context, _isUpdated),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }

  Widget _buildItemCard({
    required String soNo,
    required Map<String, dynamic> item,
  }) {
    // 1) 널 허용 캐스트 후 기본값 채우기
    final unitNm = item['unitNm'];
    final soQty = (item['soQty'] as num?)?.toInt() ?? 0;
    final stckQty = (item['stckQty'] as num?)?.toInt() ?? 0;
    final priceValue = (item['price'] as num?)?.toDouble() ?? 0.0;
    final amntValue = (item['amnt'] as num?)?.toDouble() ?? 0.0;
    final formattedPrice = formatCurrency(priceValue);
    final formattedAmnt = formatCurrency(amntValue);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ────────────────────────────────────────────────────────
          // 헤더: 품목명, 수량, 상태
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Text(
              '${item['itemNm']}${unitNm != null ? '($unitNm)' : ''}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),

          const SizedBox(height: 10),

          // ────────────────────────────────────────────────────────
          // 이미지 + 세부 정보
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
                      // 단가
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text('단가'),
                          Text(
                            '$formattedPrice원',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text('수량'),
                          Text(
                            '$soQty개',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      // 재고
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text('재고'),
                          Text(
                            '$stckQty개',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      // 재고
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text('금액'),
                          Text(
                            '$formattedAmnt원',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
