import 'package:aetteullo_idst/provider/app_state_provider.dart';
import 'package:aetteullo_idst/screen/so/so_dtl_screen.dart';
import 'package:aetteullo_idst/service/so_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/card/so_card.dart';
import 'package:aetteullo_idst/widget/filterbar/date_filter_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SoScreen extends StatefulWidget {
  const SoScreen({super.key});

  @override
  State<SoScreen> createState() => _SoScreenState();
}

class _SoScreenState extends State<SoScreen> {
  List<Map<String, dynamic>> _soList = [];
  final SoService _soService = SoService();

  DateTime? _selectedDate;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _loadSoList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadSoList() async {
    try {
      // 선택된 날짜(_selectedDate)를 soDate 파라미터로 넘깁니다.
      _soList = await _soService.getSoList(soDate: _selectedDate);
      setState(() {});
    } catch (e) {
      debugPrint('Error fetching SO list: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('수주 데이터를 가져오는 중에 에러가 발생했습니다.')),
        );
      }
    }
  }

  Future<void> _fixSo({required Map<String, dynamic> soMap}) async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
    });

    try {
      await _soService.fixSo(soNo: soMap['soNo'] as String);
      if (mounted) {
        final soHStat = context
            .read<AppStateProvider>()
            .state
            .comCodes['soHStat'];
        if (soHStat != null) {
          final stat = soHStat.where((e) => e.key == '1').first;
          setState(() {
            soMap['stat'] = stat.key;
            soMap['statNm'] = stat.name;
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('수주가 확정되었습니다.')));
        }
      }
    } on Exception catch (e) {
      debugPrint('_fixSo error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('수주 확정이 실패하였습니다..')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _rejectSo({required Map<String, dynamic> soMap}) async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
    });

    try {
      await _soService.rejectSo(soNo: soMap['soNo'] as String);
      if (mounted) {
        final soHStat = context
            .read<AppStateProvider>()
            .state
            .comCodes['soHStat'];
        if (soHStat != null) {
          final stat = soHStat.where((e) => e.key == '3').first;
          setState(() {
            soMap['stat'] = stat.key;
            soMap['statNm'] = stat.name;
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('수주가 확정되었습니다.')));
        }
      }
    } on Exception catch (e) {
      debugPrint('_rejectSo error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('수주 확정이 실패하였습니다..')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // so_h_stat (공통코드)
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(
        title: Text(
          '수주관리',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        showBasket: false,
      ),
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
                _loadSoList();
              },
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                itemCount: _soList.length,
                itemBuilder: (context, index) {
                  final soMap = _soList[index];
                  final items = (soMap['items'] as List<dynamic>)
                      .cast<Map<String, dynamic>>();

                  final soAmnt = items.fold(0.0, (acc, curr) {
                    final amnt = curr['amnt'] != null
                        ? curr['amnt'] as double
                        : (curr['price'] as double) * (curr['soQty'] as double);
                    return acc += amnt;
                  });
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SoCard(
                      partnerNm: soMap['partnerNm'],
                      stat1: soMap['stat'],
                      statNm1: soMap['statNm'],
                      no: soMap['soNo'],
                      date1: soMap['soDate'],
                      date2: soMap['deliRqstDate'],
                      amount: soAmnt,
                      statColor: _getColor(soMap['stat']),
                      onTap: () async {
                        final updated = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SoDtlScreen(soMap: soMap),
                          ),
                        );
                        if (updated != null && updated) {
                          debugPrint('updated!!!');
                          await _loadSoList();
                        }
                      },
                      onPressFix: () => _fixSo(soMap: soMap),
                      onPressReject: () => _rejectSo(soMap: soMap),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }
}
