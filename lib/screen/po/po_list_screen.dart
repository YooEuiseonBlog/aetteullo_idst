import 'dart:async';
import 'dart:convert';

import 'package:aetteullo_idst/constants/constants.dart';
import 'package:aetteullo_idst/function/color_utils.dart';
import 'package:aetteullo_idst/screen/po/po_list_dtl_screen.dart';
import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:aetteullo_idst/service/po_service.dart';
import 'package:aetteullo_idst/service/sse_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/card/po_card.dart';
import 'package:aetteullo_idst/widget/filterbar/date_filter_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:aetteullo_idst/widget/nodata/no_data.dart';
import 'package:flutter/material.dart';
import 'package:launchdarkly_event_source_client/launchdarkly_event_source_client.dart';

class PoListScreen extends StatefulWidget {
  const PoListScreen({super.key});

  @override
  State<PoListScreen> createState() => _PoListScreenState();
}

class _PoListScreenState extends State<PoListScreen> {
  List<Map<String, dynamic>> _poList = [];
  List<Map<String, dynamic>> _cnclList = [];

  final PoService _poService = PoService();
  DateTime? _selectedDate;
  bool _isFirst = true;
  bool _isLoading = false;

  SSEService? _sseService;
  StreamSubscription<MessageEvent>? _sseSub;

  @override
  void initState() {
    super.initState();
    _loadPoList();
    _loadCnclPoList();
    _initSSE();
  }

  @override
  void dispose() {
    _sseSub?.cancel();
    _sseService?.dispose();
    super.dispose();
  }

  Future<void> _initSSE() async {
    final token = await DioCookieClient().getJwtToken();
    if (token == null) return;

    _sseService = SSEService(token: token);
    final stream = await _sseService!.subscribe(IDST_PO_STAT_TOPIC);
    _sseSub = stream.listen(_updatePoStatus);
  }

  void _updatePoStatus(MessageEvent evt) {
    if (evt.type != 'trigger' || !mounted) return;

    final data = jsonDecode(evt.data.trim());
    final poNo = data['poNo'] as String? ?? '';

    setState(() {
      final idx = _poList.indexWhere((po) => (po['poNo'] as String?) == poNo);
      if (idx != -1) {
        _poList[idx]['stat'] = data['stat'];
        _poList[idx]['statNm'] = data['statNm'];
        _poList[idx]['fixYn'] = data['fixYn'];
      }
    });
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
      setState(() {
        _isLoading = false;
        if (_isFirst) _isFirst = false;
      });
    }
  }

  Future<void> _loadCnclPoList() async {
    try {
      // 선택된 날짜(_selectedDate)를 soDate 파라미터로 넘깁니다.
      _cnclList = await _poService.selectCnclPoList(poDate: _selectedDate);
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

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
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
                  _loadCnclPoList();
                },
              ),

              TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                padding: EdgeInsets.symmetric(horizontal: 15),
                labelStyle: TextStyle(fontWeight: FontWeight.bold),
                unselectedLabelStyle: TextStyle(
                  fontWeight: FontWeight.normal,
                  color: Colors.grey,
                ),
                tabs: [
                  Tab(text: '발주내역'),
                  Tab(text: '취소내역'),
                ],
              ),
              SizedBox(height: 20),
              Expanded(
                child: TabBarView(
                  children: [_buildPoListTab(), _buildCnclListTab()],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const MobileBottomNavigationBar(),
      ),
    );
  }

  Widget _buildPoListTab() {
    if (_isFirst && _isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    if (_poList.isEmpty) {
      return NoData();
    }

    return ListView.builder(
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
            statColor: getPoStatusColor(poMap['stat']),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PoListDtlScreen(poMap: poMap),
                ),
              );
              await _loadPoList();
              await _loadCnclPoList();
            },
          ),
        );
      },
    );
  }

  Widget _buildCnclListTab() {
    if (_cnclList.isEmpty) {
      return const NoData();
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
      itemCount: _cnclList.length,
      itemBuilder: (context, index) {
        final cnclPoMap = _cnclList[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: PoCard(
            partnerNm: cnclPoMap['partnerNm'] ?? '-',
            statNm1: cnclPoMap['statNm'] ?? '-',
            no: cnclPoMap['poNo'] ?? '',
            date1: cnclPoMap['poDate'] ?? '-',
            date2: cnclPoMap['deliRqstDate'] ?? '-',
            amount: cnclPoMap['amnt'] ?? 0.0,
            statColor: getPoStatusColor(cnclPoMap['stat']),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PoListDtlScreen(poMap: cnclPoMap),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
