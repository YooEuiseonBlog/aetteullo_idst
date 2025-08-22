import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:aetteullo_idst/provider/app_state_provider.dart';
import 'package:aetteullo_idst/provider/model/app_state.dart';
import 'package:aetteullo_idst/service/deli_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/button/gradient_button.dart';
import 'package:aetteullo_idst/widget/image/custom_cached_network_image.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:aetteullo_idst/widget/section/expandable_section.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ReqDeliDtlScreen extends StatefulWidget {
  final Map<String, dynamic> deliMap;
  const ReqDeliDtlScreen({super.key, required this.deliMap});

  @override
  State<ReqDeliDtlScreen> createState() => _ReqDeliDtlScreenState();
}

class _ReqDeliDtlScreenState extends State<ReqDeliDtlScreen> {
  final TextEditingController _rtnQtyCtrl = TextEditingController();
  late Map<String, dynamic> _deliMap;
  late List<ComCode> _deliStatList;
  String? _selectedDeliStat;
  bool _isLoading = false;

  bool get _enabled =>
      _selectedDeliStat != null && _selectedDeliStat != _deliMap['stat'];

  final DeliService _deliService = DeliService();

  @override
  void initState() {
    super.initState();
    _deliMap = Map<String, dynamic>.from(widget.deliMap);
    _deliStatList =
        context.read<AppStateProvider>().state.comCodes['deliStat'] ?? [];
    _selectedDeliStat = _deliMap['stat'];
  }

  @override
  void dispose() {
    _rtnQtyCtrl.dispose();
    super.dispose();
  }

  Map<String, String> parseKey(String key) {
    final parts = key.split('-');
    final procRKey = parts[0];
    final itemId = parts[1];
    return {'procRKey': procRKey, 'itemId': itemId};
  }

  Color _getDivColor(String div) {
    return switch (div) {
      '0' => Colors.green, // 일반
      '1' => Colors.red, // 반품
      _ => Colors.black, // 기타
    };
  }

  Future<void> _updateDeliStat() async {
    if (_selectedDeliStat == null || _isLoading) return;
    setState(() {
      _isLoading = true;
    });

    try {
      // api 호출
      await _deliService.updateDeliStat(
        deliCd: _deliMap['deliCd'],
        stat: _selectedDeliStat!,
      );
      setState(() {
        _deliMap['stat'] = _selectedDeliStat;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('배송 상태를 변경하였습니다.')));
    } catch (e) {
      debugPrint('err: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('배송 상태 변경 중에 에러가 발생하였습니다.')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _deliMap['items'];
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: const MobileAppBar(
        title: '배송 정보',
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
                    label: '구매업체 명',
                    value: Text(
                      _deliMap['partnerNm'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '배송코드',
                    value: Text(
                      _deliMap['deliCd'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  InfoRow(
                    label: '송장번호',
                    value: Text(
                      _deliMap['invcNo'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  InfoRow(
                    label: '배송일자',
                    value: Text(
                      formatYyyyMMdd(_deliMap['deliDate'], '-'),
                      style: const TextStyle(fontWeight: FontWeight.normal),
                    ),
                  ),
                  InfoRow(label: '우편번호', value: _deliMap['endZipCd']),
                  InfoRow(label: '주소', value: _deliMap['endAddr']),
                  InfoRow(label: '상세주소', value: _deliMap['endAddrDtl']),
                  InfoRow(
                    label: '유형',
                    value: Text(
                      getOrHyphen(_deliMap['deliDivNm']),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getDivColor(_deliMap['deliDiv']),
                      ),
                    ),
                  ),
                  InfoRow(
                    label: '배송비',
                    value: Text(
                      getOrHyphen('${formatCurrency(_deliMap['deliFee'])}원'),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '상태',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(
                        width: 150,
                        child: DropdownButtonFormField(
                          alignment: Alignment.centerRight,
                          iconEnabledColor: Colors.green,
                          iconDisabledColor: Colors.grey,
                          dropdownColor: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          decoration: InputDecoration(border: InputBorder.none),
                          hint: Text('선택'),
                          isExpanded: true,
                          value: _selectedDeliStat,
                          items: _deliStatList
                              .map(
                                (stat) => DropdownMenuItem(
                                  alignment: Alignment.centerRight,
                                  value: stat.key,
                                  child: Text(
                                    stat.name,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedDeliStat = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 15),

              /// [품목정보 섹션]
              ExpandableSection(
                title: '품목정보',
                isExpanded: items.isNotEmpty,
                children: [
                  // ListView.separated 하나를 자식으로 넣습니다.
                  ListView.separated(
                    // 높이를 자식들 크기에 맞춰 줄이고,
                    shrinkWrap: true,
                    // 내부에서 스크롤 안 되게 막고,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return _buildDeliItemCard(context: context, item: item);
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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: GradientButton(
                        mode: _enabled ? ButtonMode.success : ButtonMode.rest,
                        title: '저장',
                        onTap: _enabled ? _updateDeliStat : null,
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
      bottomNavigationBar: MobileBottomNavigationBar(),
    );
  }

  Widget _buildDeliItemCard({
    required BuildContext context,
    required Map<String, dynamic> item,
  }) {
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
                  '${item['itemNm']}(${item['deliQty'].toInt()}${item['unitNm']})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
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
                          const Text('수량'),
                          Text(
                            '${(item['deliQty'] as double).toInt()}개',
                            style: const TextStyle(
                              color: Colors.green,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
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
                          const Text('제조사'),
                          Text(
                            item['mnfct'],
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('제조국'),
                          Text(
                            '${item['origin']}',
                            style: const TextStyle(fontSize: 14),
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
