import 'package:aetteullo_idst/screen/po/po_list_dtl_screen.dart';
import 'package:aetteullo_idst/service/po_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/card/po_card.dart';
import 'package:aetteullo_idst/widget/filterbar/date_filter_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:aetteullo_idst/widget/nodata/no_data.dart';
import 'package:flutter/material.dart';

class PoListScreen extends StatefulWidget {
  const PoListScreen({super.key});

  @override
  State<PoListScreen> createState() => _PoListScreenState();
}

class _PoListScreenState extends State<PoListScreen> {
  List<Map<String, dynamic>> _poList = [];
  final PoService _poService = PoService();
  DateTime? _selectedDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPoList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadPoList() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      // 선택된 날짜(_selectedDate)를 soDate 파라미터로 넘깁니다.
      _poList = await _poService.selectPoList(poDate: _selectedDate);
      setState(() {});
    } catch (e) {
      debugPrint('Error fetching SO list: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('수주 데이터를 가져오는 중에 에러가 발생했습니다.')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // so_h_stat (공통코드)
  /// 0: 접수, 1: 수주확정, 2: 주문취소, 3: 주문거절
  Color _getColor(String stat) {
    return switch (stat) {
      '0' => Colors.grey, // 접수
      '1' => Colors.orange, // 발주 취소
      '2' => Colors.red, // 벌주 거절
      '3' => Colors.blue, // 부분 입고
      '4' => Colors.green,
      _ => Colors.black, // 기타
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(title: '발주내역', showBasket: false),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── 상단 단일 날짜 필터 바 ───────────────────
            DateFilterBar(
              initialDate: _selectedDate,
              onDateChanged: (date) {
                _selectedDate = date;
                _loadPoList();
              },
            ),
            const SizedBox(height: 10),

            Builder(
              builder: (context) {
                if (_isLoading) {
                  return const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                if (_poList.isEmpty) {
                  return const Expanded(child: NoData());
                }

                return Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    itemCount: _poList.length,
                    itemBuilder: (context, index) {
                      final poMap = _poList[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PoCard(
                          partnerNm: poMap['partnerNm'] ?? '-',
                          statNm1: poMap['statNm'] ?? '-',
                          no: poMap['poNo'] ?? '',
                          date1: poMap['poDate'] ?? '-',
                          date2: poMap['deliRqstDate'] ?? '-',
                          amount: poMap['amnt'] ?? 0.0,
                          statColor: _getColor(poMap['stat']),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PoListDtlScreen(poMap: poMap),
                              ),
                            );
                            await _loadPoList();
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }
}
