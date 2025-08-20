import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:aetteullo_idst/model/address_model.dart';
import 'package:aetteullo_idst/provider/user_provider.dart';
import 'package:aetteullo_idst/screen/addr/search_addr_screen.dart';
import 'package:aetteullo_idst/screen/po/po_list_screen.dart';
import 'package:aetteullo_idst/screen/po/po_success_screen.dart';
import 'package:aetteullo_idst/service/po_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/button/gradient_button.dart';
import 'package:aetteullo_idst/widget/image/custom_cached_network_image.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:aetteullo_idst/widget/section/expandable_section.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class SubmitPoScreen extends StatefulWidget {
  final List<Map<String, dynamic>> poItems;
  const SubmitPoScreen({super.key, required this.poItems});

  @override
  State<SubmitPoScreen> createState() => _SubmitPoScreenState();
}

class _SubmitPoScreenState extends State<SubmitPoScreen> {
  late List<Map<String, dynamic>> _poItems;
  bool _isLoading = false;
  final TextEditingController _memoController = TextEditingController();
  final TextEditingController _zipCdController = TextEditingController();
  final TextEditingController _addrController = TextEditingController();
  final TextEditingController _addrDtlController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final PoService _poService = PoService();

  final FocusNode _memoFocusNode = FocusNode();
  final FocusNode _addrDtlFocusNode = FocusNode();
  DateTime? _selectedDate;

  double get _poAmnt => _poItems.fold(
    0.0,
    (prev, curr) => prev + (curr['price'] as double) * (curr['qty'] as double),
  );

  @override
  void initState() {
    super.initState();
    _poItems = widget.poItems;
    // 포커스 변화마다 rebuild 하도록
    // _memoFocusNode.addListener(() => setState(() {}));
    // _addrDtlFocusNode.addListener(() => setState(() {}));

    final user = context.read<UserProvider>().state;
    _zipCdController.text = user.zipCd;
    _addrController.text = user.addr;
    _addrDtlController.text = user.addrDtl;

    final now = DateTime.now();
    _selectedDate = now;
    _dateController.text = DateFormat('yyyy-MM-dd').format(now);
  }

  @override
  void dispose() {
    _dateController.dispose();
    _memoFocusNode.dispose();
    _addrDtlFocusNode.dispose();
    _memoController.dispose();
    _zipCdController.dispose();
    _addrController.dispose();
    _addrDtlController.dispose();
    super.dispose();
  }

  void searchAddr() async {
    final juso = await Navigator.push<Juso>(
      context,
      MaterialPageRoute(builder: (_) => const SearchAddrScreen()),
    );

    if (juso != null) {
      setState(() {
        _zipCdController.text = juso.zipNo;
        _addrController.text = juso.roadAddr;
      });
    }

    _addrDtlFocusNode.requestFocus();
  }

  Future<void> _showDatePicker() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      helpText: '날짜를 선택하세요',
      cancelText: '취소',
      confirmText: '확인',
      locale: const Locale('ko'),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        // DateFormat을 이용해 'yyyy-MM-dd' 형식으로 포맷팅
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _submitOrder() async {
    if (_isLoading) return;
    _isLoading = true;
    try {
      if (_addrController.text.trim().isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('주소를 검색해서 넣어주세요.')));
        return;
      }
      if (_addrDtlController.text.trim().isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('상세주소를 입력해주세요.')));
        return;
      }

      if (_selectedDate == null || _dateController.text.trim().isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('배송요청일을 입력해주세요.')));
        return;
      }

      await _poService.submitOrder(
        zipCd: _zipCdController.text.trim(),
        addr: _addrController.text.trim(),
        addrDtl: _addrDtlController.text.trim(),
        deliRqstDate: _selectedDate!,
        items: _poItems,
      );

      if (mounted) {
        // 1) 현재까지 쌓인 모든 라우트를 팝하고 첫 번째(홈) 화면으로 돌아간다
        Navigator.of(context).popUntil((route) => route.isFirst);

        // 2) OrderListScreen을 푸시
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PoListScreen()));

        // 3) 이어서 OrderSuccessScreen을 푸시
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const PoSuccessScreen()));
      }
    } on Exception catch (e) {
      debugPrint('$e');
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
        title: Text(
          '발주신청',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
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
                title: '발주 정보',
                isExpanded: true,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '주소',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Flexible(
                        fit: FlexFit.tight,
                        flex: 1,
                        child: InputField(
                          controller: _zipCdController,
                          borderColor: Colors.grey,
                          hintText: '우편번호',
                          onTap: searchAddr,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 3,
                        fit: FlexFit.tight,
                        child: InputField(
                          controller: _addrController,
                          borderColor: Colors.grey,
                          hintText: '주소',
                          onTap: searchAddr,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '상세주소',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  InputField(
                    controller: _addrDtlController,
                    focusNode: _addrDtlFocusNode,
                    hintText: '상세주소',
                    borderColor: _addrDtlFocusNode.hasFocus
                        ? Colors.green
                        : Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '배송요청일',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  InputField(
                    controller: _dateController,
                    hintText: '배송요청일',
                    onTap: () async {
                      await _showDatePicker();
                    },
                    borderColor: Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '메모',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 5),
                  InputField(
                    controller: _memoController,
                    focusNode: _memoFocusNode,
                    hintText: '메모',
                    borderColor: _memoFocusNode.hasFocus
                        ? Colors.green
                        : Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 15),

              /// [품목정보 섹션]
              ExpandableSection(
                title: '품목정보',
                isExpanded: true,
                children: [
                  // ListView.separated 하나를 자식으로 넣습니다.
                  ListView.separated(
                    // 높이를 자식들 크기에 맞춰 줄이고,
                    shrinkWrap: true,
                    // 내부에서 스크롤 안 되게 막고,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _poItems.length,
                    itemBuilder: (context, index) {
                      final detail = _poItems[index];
                      return _buildItemCard(poItem: detail);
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
                        title: '${formatCurrency(_poAmnt)}원 발주신청',
                        onTap: _submitOrder,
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

  Widget _buildItemCard({required Map<String, dynamic> poItem}) {
    final formattedPrice = formatCurrency(poItem['price'] as double? ?? 0.0);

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
                  '${poItem['itemNm']}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const Text(
                  ' | ',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  poItem['supplyType'] == '0' ? '견적' : '일반',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.blue,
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
                imageUrl: poItem['image1'],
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
                          const Text('구매처'),
                          Text(
                            '${poItem['partnerNm']}',
                            style: const TextStyle(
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
                          const Text('단가'),
                          Text(
                            '$formattedPrice원',
                            style: const TextStyle(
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
                          const Text('수량'),
                          Text(
                            '${poItem['unitNm']}',
                            style: const TextStyle(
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
                          const Text('수량'),
                          Text(
                            '${(poItem['qty'] as double).toInt()}개',
                            style: const TextStyle(
                              color: Colors.blue,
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
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '금액',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Text(
                '${formatCurrency((poItem['price'] * poItem['qty']) as num)}원',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class InputField extends StatelessWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final double height;
  final Color borderColor;
  final String? hintText;
  final VoidCallback? onTap;
  final void Function(String)? onSubmitted;
  const InputField({
    super.key,
    this.controller,
    this.focusNode,
    this.height = 40.0,
    this.borderColor = Colors.grey,
    this.hintText,
    this.onTap,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final isReadOnly = onTap != null;

    return Container(
      height: height,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        readOnly: isReadOnly,
        onSubmitted: onSubmitted,
        onTap: onTap,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.zero,
          hintText: hintText,
        ),
      ),
    );
  }
}
