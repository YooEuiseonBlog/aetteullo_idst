import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:aetteullo_idst/service/vact_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:aetteullo_idst/widget/nodata/no_data.dart';
import 'package:flutter/material.dart';

class VactScreen extends StatefulWidget {
  const VactScreen({super.key});

  @override
  State<VactScreen> createState() => _VactScreenState();
}

class _VactScreenState extends State<VactScreen> {
  late List<Map<String, dynamic>> _vactList;
  // final List<Map<String, dynamic>> _vactList = [
  //   {
  //     'submId': 'COMP001',
  //     'submNm': '테크솔루션(주)',
  //     'ptnrCd': 'PARTNER123',
  //     'amt': 1500000,
  //     'bankNm': '국민은행',
  //     'holder': '테크솔루션',
  //     'vactNo': '123456-78-901234',
  //     'byrNm': '김철수',
  //     'prdNm': 'IT 컨설팅 서비스',
  //     'expDt': '20241201',
  //   },
  //   {
  //     'submId': 'COMP002',
  //     'submNm': '디지털미디어(주)',
  //     'ptnrCd': 'PARTNER123',
  //     'amt': 2300000,
  //     'bankNm': '신한은행',
  //     'holder': '디지털미디어',
  //     'vactNo': '987654-32-109876',
  //     'byrNm': '박영희',
  //     'prdNm': '웹사이트 개발',
  //     'expDt': '20241125',
  //   },
  //   {
  //     'submId': 'COMP001',
  //     'submNm': '테크솔루션(주)',
  //     'ptnrCd': 'PARTNER123',
  //     'amt': 850000,
  //     'bankNm': '국민은행',
  //     'holder': '테크솔루션',
  //     'vactNo': '555777-89-123456',
  //     'byrNm': '이민수',
  //     'prdNm': '모바일 앱 개발',
  //     'expDt': '20241220',
  //   },
  //   {
  //     'submId': 'COMP003',
  //     'submNm': '스마트시스템즈',
  //     'ptnrCd': 'PARTNER123',
  //     'amt': 4200000,
  //     'bankNm': '우리은행',
  //     'holder': '스마트시스템즈',
  //     'vactNo': '111222-33-445566',
  //     'byrNm': '최영진',
  //     'prdNm': 'ERP 시스템 구축',
  //     'expDt': '20241115',
  //   },
  //   {
  //     'submId': 'COMP002',
  //     'submNm': '디지털미디어(주)',
  //     'ptnrCd': 'PARTNER123',
  //     'amt': 950000,
  //     'bankNm': '신한은행',
  //     'holder': '디지털미디어',
  //     'vactNo': '777888-99-001122',
  //     'byrNm': '정수현',
  //     'prdNm': 'UI/UX 디자인',
  //     'expDt': '20241210',
  //   },
  // ];

  late VactService _vactService;
  String? _selectedSubmId;
  bool _isLoading = false;

  List<Map<String, dynamic>> get _dispList => _vactList
      .where((vact) => (vact['submId'] as String) == _selectedSubmId)
      .toList();

  List<Map<String, dynamic>> get _submList {
    final Set<String> seenSubmIds = <String>{};
    final List<Map<String, dynamic>> uniqueSubmList = [];

    for (final vact in _vactList) {
      final submId = vact['submId'] as String;
      if (!seenSubmIds.contains(submId)) {
        seenSubmIds.add(submId);
        uniqueSubmList.add({'key': submId, 'name': vact['submNm'] as String});
      }
    }

    return uniqueSubmList;
  }

  @override
  void initState() {
    super.initState();
    _vactService = VactService();
    _loadVactList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadVactList() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
    });
    try {
      final rawList = await _vactService.selectVactList();
      setState(() {
        _vactList = rawList;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: MobileAppBar(title: '가상계좌 관리'),
      body: Builder(
        builder: (context) {
          if (_isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    labelStyle: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  value: _selectedSubmId,
                  hint: Text('선택'),
                  items: _submList
                      .map(
                        (subm) => DropdownMenuItem<String>(
                          value: subm['key'],
                          child: Text(subm['name']),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedSubmId = value;
                    });
                  },
                ),
                SizedBox(height: 20),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (_selectedSubmId == null || _selectedSubmId!.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.ads_click,
                                size: 40,
                                color: Colors.green,
                              ),
                              SizedBox(height: 18),
                              Text(
                                '파트너사를 선택해주세요.',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        );
                      } else if (_dispList.isEmpty) {
                        return NoData();
                      } else {
                        return ListView.builder(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          itemCount: _dispList.length,
                          itemBuilder: (context, index) {
                            final vactData = _dispList[index];
                            return _buildVactCard(data: vactData);
                          },
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: MobileBottomNavigationBar(),
    );
  }

  Widget _buildVactCard({required Map<String, dynamic> data}) {
    return Card(
      margin: EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${data['submNm']}',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  '~ ${formatYyyyMMdd(data['expDt'], '-')}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('계좌번호', style: TextStyle(fontWeight: FontWeight.normal)),
                Text(
                  '${data['vactNo']}',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('예금주', style: TextStyle(fontWeight: FontWeight.normal)),
                Text(
                  '${data['holder']}',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('금액', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  formatCurrency(data['amt'] ?? 0),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
