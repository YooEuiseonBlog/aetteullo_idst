import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:aetteullo_idst/screen/deli/res/res_deli_dtl_screen.dart';
import 'package:aetteullo_idst/service/deli_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:aetteullo_idst/widget/nodata/no_data.dart';
import 'package:flutter/material.dart';

class ResDeliScreen extends StatefulWidget {
  const ResDeliScreen({super.key});

  @override
  State<ResDeliScreen> createState() => _ResDeliScreenState();
}

class _ResDeliScreenState extends State<ResDeliScreen> {
  final DeliService _deliService = DeliService();
  late Future<List<Map<String, dynamic>>> _deliList;
  // late Future<List<Map<String, dynamic>>> _rtnList;

  @override
  void initState() {
    super.initState();
    _loadDeliList();
    // _loadRtnList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadDeliList() async {
    var rawList = _deliService.selectResDeliList();
    setState(() {
      _deliList = rawList;
    });
  }

  // Future<void> _loadRtnList() async {
  //   var rawList = _deliService.selectResRtnList();
  //   setState(() {
  //     _rtnList = rawList;
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(title: '배송 관리'),
      // TabBarView 로 두 개 페이지 분리
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _deliList,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final data = snap.data;
            if (data == null || data.isEmpty) {
              return const NoData();
            }
            return ListView.builder(
              itemCount: data.length,
              itemBuilder: (_, i) => _buildDeliCard(item: data[i]),
            );
          },
        ),
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }

  Widget _buildDeliCard({required Map<String, dynamic> item}) {
    final items = (item['items'] as List<dynamic>).cast<Map<String, dynamic>>();
    final firstItemNm = items.first['itemNm'];
    final itemCount = items.length;

    final title = '$firstItemNm ${itemCount > 1 ? '외 ${itemCount - 1}건' : ''}';

    final amnt = items.fold(
      0.0,
      (acc, i) => acc +=
          (i['price'] as double? ?? 0.0) * (i['deliQty'] as double? ?? 0.0),
    );

    final deliComNm = item['deliComNm'] as String? ?? '-';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 4,
      color: Colors.white,
      child: InkWell(
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ResDeliDtlScreen(deliMap: item)),
          );
          _loadDeliList();
          // _loadRtnList();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatYyyyMMdd(item['deliDate'], '-'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 10,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.blue,
                          ),
                        ),
                        Text(
                          '${item['statNm']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('배송업체', style: TextStyle(fontSize: 14)),
                        Text(
                          deliComNm,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '금액',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${formatCurrency(amnt)}원',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
