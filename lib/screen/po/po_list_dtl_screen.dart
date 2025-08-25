import 'package:aetteullo_idst/function/color_utils.dart';
import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:aetteullo_idst/provider/app_state_provider.dart';
import 'package:aetteullo_idst/service/po_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/button/gradient_button.dart';
import 'package:aetteullo_idst/widget/image/custom_cached_network_image.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:aetteullo_idst/widget/section/expandable_section.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PoListDtlScreen extends StatefulWidget {
  final Map<String, dynamic> poMap;
  const PoListDtlScreen({super.key, required this.poMap});

  @override
  State<PoListDtlScreen> createState() => _PoListDtlScreenState();
}

class _PoListDtlScreenState extends State<PoListDtlScreen> {
  late Map<String, dynamic> _poMap;
  late List<Map<String, dynamic>> _items;
  late PoService _poService;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // 위젯 파라미터를 상태 변수로 복사
    _poMap = Map<String, dynamic>.from(widget.poMap);
    _items = List<Map<String, dynamic>>.from(_poMap['items'] as List);
    _poService = PoService();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _submitCancel() async {
    final poStat = context.read<AppStateProvider>().state.comCodes['poStat'];
    final poNo = _poMap['poNo'] as String?;
    final statNm = poStat?.where((st) => st.key == '8').first.name;
    if (poNo == null || _isLoading) return;
    setState(() {
      _isLoading = true;
    });

    try {
      await _poService.submitCancel(poNo: poNo);
      setState(() {
        _poMap['stat'] = '8';
        _poMap['statNm'] = statNm;
        _poMap['fixYn'] = 'Y';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('발주 취소가 되었습니다.')));
      });
    } on Exception catch (e) {
      debugPrint('err: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('발주 취소 중에 에러가 발생하였습니다.')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: const MobileAppBar(
        title: '발주 정보',
        showSearch: false,
        showBasket: false,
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
                    label: '업체명',
                    value: Text(
                      getOrHyphen(_poMap['partnerNm']),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '발주번호',
                    value: Text(
                      getOrHyphen(_poMap['poNo']),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  InfoRow(
                    label: '주문일',
                    value: Text(
                      getOrHyphen(formatYyyyMMdd(_poMap['poDate'], '-')),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  InfoRow(
                    label: '배송 요청일',
                    value: getOrHyphen(
                      formatYyyyMMdd(_poMap['deliRqstDate'], '-'),
                    ),
                  ),
                  InfoRow(label: '우편번호', value: getOrHyphen(_poMap['zipCd'])),
                  InfoRow(label: '주소', value: getOrHyphen(_poMap['addr'])),
                  InfoRow(label: '상세주소', value: getOrHyphen(_poMap['addrDtl'])),
                  InfoRow(
                    label: '상태',
                    value: Text(
                      getOrHyphen(_poMap['statNm']),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: getPoStatusColor(_poMap['stat']),
                      ),
                    ),
                  ),
                  if (!['1', '2'].contains(_poMap['stat']))
                    InfoRow(
                      label: '배송상태',
                      value: Text(
                        getOrHyphen(_poMap['deliStatNm']),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: getDeliStatColor(_poMap['deliStat']),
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
                      final detail = _items[index];
                      return _buildItemCard(item: detail);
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
              if (_poMap['stat'] == '0' && _poMap['fixYn'] != 'Y')
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: GradientButton(
                          mode: ButtonMode.alert,
                          title: '취소',
                          onTap: _submitCancel,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: GradientButton(
                          title: '뒤로가기',
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }

  Widget _buildItemCard({required Map<String, dynamic> item}) {
    final formattedPrice = formatCurrency(item['price'] as double? ?? 0.0);
    final formattedAmnt = formatCurrency(item['price'] * item['poQty']);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '${item['itemNm']}(${item['poQty'].toInt()})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                if (!['1', '2'].contains(_poMap['stat'])) ...[
                  const Text(
                    ' | ',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    '${item['deliStatNm']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ],
            ),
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
                          const Text('제조사'),
                          Text(
                            '${item['mnfct']}/${item['origin']}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('단위'),
                          Text(
                            item['unitNm'],
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('단가'),
                          Text(
                            '$formattedPrice원',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('금액'),
                          Text(
                            '$formattedAmnt원',
                            style: const TextStyle(
                              color: Colors.green,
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
            ],
          ),
        ],
      ),
    );
  }
}
