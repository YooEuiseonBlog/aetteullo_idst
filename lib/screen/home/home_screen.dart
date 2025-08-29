import 'package:aetteullo_idst/constants/shorcuts.dart';
import 'package:aetteullo_idst/function/device_utils.dart';
import 'package:aetteullo_idst/function/dialog_utils.dart';
import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:aetteullo_idst/observer/route_observer.dart';
import 'package:aetteullo_idst/service/common_service.dart';
import 'package:aetteullo_idst/service/dio_service.dart';
import 'package:aetteullo_idst/service/fcm_service.dart';
import 'package:aetteullo_idst/service/summary_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  Map<String, int> _summary = {'soCnt': 0, 'deliCnt': 0, 'undeliCnt': 0};

  Map<String, int> _poSummary = {'todayPoCnt': 0, 'poDeliCnt': 0};

  final CommonService _commonService = CommonService();
  final SummaryService _summaryService = SummaryService();
  final FcmService _fcmService = FcmService();

  @override
  void initState() {
    super.initState();
    _loadSummary();
    _commonService.updateAndSetCurrentUser(context);
    _commonService.updateCategories(context);
    _commonService.updateStatCodes(context);
    _commonService.updateDeliComList(context);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final modalRoute = ModalRoute.of(context);
    if (modalRoute is PageRoute) {
      routeObserver.subscribe(this, modalRoute);
    }
  }

  @override
  void didPopNext() {
    // 뒤로 와서 화면이 다시 보여질 때마다 0으로 초기화
    _commonService.setNavIndex(context, 0);
    _loadSummary();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  Future<void> _loadSummary() async {
    try {
      _summary = await _summaryService.getIDSTSummary();
      _poSummary = await _summaryService.getIDSTPoSummary();
    } catch (e) {
      debugPrint('_loadSummary: $e');
    } finally {
      setState(() {});
    }
  }

  Widget _buildHeaderSection() {
    final user = _commonService.getCurrentUser(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.green,
      ),
      child: Row(
        children: [
          // 좌측 텍스트
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '환영합니다.',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  '${user.userNm} 님',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // 우측 프로필 아이콘
          const CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white24,
            child: Icon(Icons.person, color: Colors.white),
          ),
        ],
      ),
    );
  }

  // 바로가기 섹션 위젯 메서드
  Widget _buildShortcutSection({required List<Map<String, dynamic>> shorcuts}) {
    // onTap: (BuildContext) → void 로 정의

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: GridView.count(
        crossAxisCount: 3,
        // 1:1 비율로 정사각형 셀을 만들고...
        childAspectRatio: 1,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: shorcuts.map((item) {
          final onTapWithContext =
              item['onTap'] as void Function(BuildContext)?;
          return InkWell(
            onTap: onTapWithContext != null
                ? () => onTapWithContext(context)
                : null,
            borderRadius: BorderRadius.circular(8),
            // Column 자체가 셀 크기를 꽉 채우므로…
            child: Column(
              // 세로·가로 중앙 정렬
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  item['icon'] as IconData,
                  size: 36,
                  color: item['color'] as Color? ?? Colors.green,
                ),
                const SizedBox(height: 8),
                Text(
                  item['label'] as String,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  /// 주문·배송 현황 섹션 위젯 메서드
  Widget _buildPoSummarySection() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _statusItem(
                    title: '금일 발주 현황',
                    countText:
                        '${formatCurrency(_poSummary['todayPoCnt'] as int)} 건',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _statusItem(
                    title: '배송 예정 현황',
                    countText:
                        '${formatCurrency(_poSummary['poDeliCnt'] as int)} 건',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 주문·배송 현황 섹션 위젯 메서드
  Widget _buildSoSummarySection() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _statusItem(
                    title: '금일 수주 현황',
                    countText: '${formatCurrency(_summary['soCnt'] as int)} 건',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _statusItem(
                    title: '금주 배송 현황',
                    countText:
                        '${formatCurrency(_summary['deliCnt'] as int)} 건',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // 하단 1개
            _statusItem(
              title: '미배송 현황',
              countText: '${formatCurrency(_summary['undeliCnt'] as int)} 건',
            ),
          ],
        ),
      ),
    );
  }

  /// 개별 타일 위젯
  Widget _statusItem({required String title, required String countText}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 14, color: Colors.black54),
        ),
        const SizedBox(height: 4),
        Text(
          countText,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Future<void> _onExit() async {
    print('앱 종료 전 작업 수행');
    try {
      final deviceId = await getDeviceId();
      await DioCookieClient().logout();
      _fcmService.deleteFcmToken(deviceId: deviceId!);
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/login',
          (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      print('앱 종료 전 API 호출 실패: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        await showExitConfirmDialog(
          context,
          onExit: _onExit,
          title: '로그아웃',
          content: '로그아웃을 하시겠습니까?',
          submitBtn: '로그아웃',
          onOff: false, // 앱 종료하지 않음
        );
      },
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: const MobileAppBar(),
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Column(
              children: [
                _buildHeaderSection(),
                const SizedBox(height: 16),
                const TabBar(
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: TextStyle(fontWeight: FontWeight.bold),
                  unselectedLabelStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                  tabs: [
                    Tab(text: '구매'),
                    Tab(text: '판매'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildPoTab(), // 첫 번째 탭(수주) 내용
                      _buildSoTab(), // 두 번째 탭(배송) 내용
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: const MobileBottomNavigationBar(),
        ),
      ),
    );
  }

  Widget _buildPoTab() {
    // 기존에 수주 화면으로 쓰던 위젯들
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // _buildHeaderSection(),
          // const SizedBox(height: 16),
          _buildShortcutSection(shorcuts: poShortcuts),
          const SizedBox(height: 16),
          _buildPoSummarySection(),
        ],
      ),
    );
  }

  Widget _buildSoTab() {
    // 배송 탭 전용 화면을 여기서 구성하세요
    // 예: 배송 현황 요약, 리스트 등
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // _buildHeaderSection(),
          // const SizedBox(height: 16),
          _buildShortcutSection(shorcuts: soShortcuts),
          const SizedBox(height: 16),
          _buildSoSummarySection(),
        ],
      ),
    );
  }
}
