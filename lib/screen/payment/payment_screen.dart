import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:aetteullo_idst/observer/route_observer.dart';
import 'package:aetteullo_idst/screen/payment/payment_dtl_screen.dart';
import 'package:aetteullo_idst/screen/payment/submit_payment_screen.dart';
import 'package:aetteullo_idst/service/payment_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:aetteullo_idst/widget/nodata/no_data.dart';
import 'package:flutter/material.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> with RouteAware {
  final double _height = 90;
  final PaymentService _paymentService = PaymentService();
  List<Map<String, dynamic>> _paymentList = [];
  Map<String, String> _partnerMap = {};
  String? _selectPartnerCd;
  bool _isLoading = false;

  double get _totRmnAmnt => _paymentList.fold(
    0.0,
    (acc, payment) => acc + (payment['rmnAmnt'] as double),
  );

  @override
  void initState() {
    super.initState();
    _loadPurLdgrPartners();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context) as PageRoute);
  }

  @override
  void didPopNext() {
    // _loadPaymentList();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  Future<void> _loadPurLdgrList() async {
    if (_isLoading) return;
    if (_selectPartnerCd == null) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final rawList = await _paymentService.selectPurLdgrList(
        partnerCd: _selectPartnerCd!,
      );
      setState(() {
        _paymentList = rawList;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadPurLdgrPartners() async {
    final partnerMap = await _paymentService.selectPurLdgrPartners();
    setState(() {
      _partnerMap = partnerMap;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(title: '결제 관리'),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Flexible(
                    fit: FlexFit.tight,
                    child: Text(
                      '판매사',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Flexible(
                    flex: 3,
                    fit: FlexFit.tight,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green, width: 2),
                      ),
                      child: DropdownButtonFormField<String>(
                        iconEnabledColor: Colors.green,
                        iconDisabledColor: Colors.green,
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.only(left: 15),
                        ),
                        hint: Text('선택'),
                        value: _selectPartnerCd,
                        items: _partnerMap.entries
                            .map(
                              (entry) => DropdownMenuItem<String>(
                                value: entry.key,
                                child: Text(
                                  entry.value,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade700,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectPartnerCd = val;
                          });

                          _loadPurLdgrList();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10),
            Divider(thickness: 2),
            SizedBox(height: 15),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (_isLoading) {
                    return Center(child: CircularProgressIndicator());
                  }

                  if (_selectPartnerCd == null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center, // 수직 중앙
                        crossAxisAlignment: CrossAxisAlignment.center, // 수평 중앙
                        children: [
                          Icon(
                            Icons.ads_click_outlined,
                            size: 50,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            '판매사를 선택해주세요.',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFBDC0C4),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  if (_paymentList.isEmpty) {
                    return NoData();
                  }

                  return ListView.builder(
                    padding: EdgeInsets.only(bottom: _height),
                    itemCount: _paymentList.length,
                    itemBuilder: (context, index) {
                      final payment = _paymentList[index];
                      return _buildDeliCard(item: payment);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomSheet: _buildBottomSheet(),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }

  Widget _buildDeliCard({required Map<String, dynamic> item}) {
    final List<Map<String, dynamic>> items = (item['items'] as List)
        .cast<Map<String, dynamic>>();

    var title = '';
    if (items.length > 1) {
      title = '${items.first['itemNm']} 외 ${items.length - 1}';
    } else {
      title = items.first['itemNm'];
    }

    return Card(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(10),
      ),
      margin: const EdgeInsets.only(bottom: 15),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PaymentDtlScreen(item: item)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: ListTile(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${formatCurrency(item['rmnAmnt'])}원',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const Text('구매 금액:'),
                    const SizedBox(width: 10),
                    Text(
                      '${formatCurrency(item['purAmnt'])}원',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    const Text('결제 금액:'),
                    const SizedBox(width: 10),
                    Text(
                      '${formatCurrency(item['payAmnt'])}원',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey,
              size: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSheet() {
    return Container(
      height: _height,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.credit_card, color: Colors.green, size: 30),
          const SizedBox(width: 8),
          const Text(
            '미수금 결제',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: _totRmnAmnt > 0
                ? () async {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            SubmitPaymentScreen(payments: _paymentList),
                      ),
                    );
                  }
                : null,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _totRmnAmnt > 0
                    ? Colors.green
                    : Colors.grey, // 버튼 색상과 통일
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${formatCurrency(_totRmnAmnt)}원 결제',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
