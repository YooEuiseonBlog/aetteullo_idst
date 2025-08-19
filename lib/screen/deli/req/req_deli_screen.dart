import 'package:flutter/material.dart';

class ReqDeliListScreen extends StatefulWidget {
  const ReqDeliListScreen({super.key});

  @override
  State<ReqDeliListScreen> createState() => _ReqDeliListScreenState();
}

class _ReqDeliListScreenState extends State<ReqDeliListScreen> with RouteAware {
  List<Map<String, dynamic>> _deliList = [];
  final DeliService _deliService = DeliService();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadDeliList();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final modalRoute = ModalRoute.of(context);
    if (modalRoute is PageRoute) {
      // PageRoute 이어야 구독 가능
      routeObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void didPopNext() {
    _loadDeliList();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  Future<void> _loadDeliList() async {
    try {
      // 선택된 날짜(_selectedDate)를 soDate 파라미터로 넘깁니다.
      _deliList = await _deliService.selectDeliList(deliDate: _selectedDate);
      setState(() {});
    } catch (e) {
      debugPrint('Error fetching SO list: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('배송 데이터를 가져오는 중에 에러가 발생했습니다.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(
        title: '배송 요청',
        showBasket: false,
        showSearch: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── 상단 단일 날짜 필터 바 ───────────────────
            Row(
              children: [
                Expanded(
                  child: DateFilterBar(
                    initialDate: _selectedDate,
                    onDateChanged: (date) {
                      _selectedDate = date;
                      _loadDeliList();
                    },
                  ),
                ),
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RegDeliScreen(),
                        settings: const RouteSettings(name: 'regDeli'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add, size: 30),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 5),
                itemCount: _deliList.length,
                itemBuilder: (context, index) {
                  final deliMap = _deliList[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: DeliCard(
                      invcNo: deliMap['invcNo'] as String? ?? '-',
                      partnerNm: deliMap['partnerNm'],
                      stat: deliMap['stat'] ?? '0',
                      statNm: deliMap['statNm'] ?? '',
                      deliDiv: deliMap['deliDiv'] ?? '',
                      deliDivNm: deliMap['deliDivNm'] as String? ?? '-',
                      deliFee: deliMap['deliFee'] as double? ?? 0.0,
                      deliDate: deliMap['deliDate'] ?? '',
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ReqDeliListDtlScreen(deliMap: deliMap),
                          ),
                        );
                        await _loadDeliList();
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(),
    );
  }
}
