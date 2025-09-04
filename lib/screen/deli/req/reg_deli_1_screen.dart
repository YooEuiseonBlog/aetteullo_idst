import 'dart:math';

import 'package:aetteullo_idst/formatter/formatter.dart';
import 'package:aetteullo_idst/function/date_utils.dart';
import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:aetteullo_idst/model/address_model.dart';
import 'package:aetteullo_idst/provider/app_state_provider.dart';
import 'package:aetteullo_idst/provider/model/app_state.dart';
import 'package:aetteullo_idst/provider/user_provider.dart';
import 'package:aetteullo_idst/screen/addr/search_addr_screen.dart';
import 'package:aetteullo_idst/screen/deli/req/reg_deli_2_screen.dart';
import 'package:aetteullo_idst/service/common_service.dart';
import 'package:aetteullo_idst/service/deli_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:aetteullo_idst/widget/textfield/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class RegDeli1Screen extends StatefulWidget {
  const RegDeli1Screen({super.key});

  @override
  State<RegDeli1Screen> createState() => _RegDeli1ScreenState();
}

class _RegDeli1ScreenState extends State<RegDeli1Screen> {
  // 선택된 key 값을 저장할 변수
  String? _selectedOwnDeliComKey;
  String? _selectedPartnerKey;
  DateTime? _selectedDeliDate;

  String? _sZipCd;
  String? _sAddr;

  String? _eZipCd;
  String? _eAddr;

  // 실제 Dropdown 에 뿌릴 ComCode 리스트
  late List<Map<String, dynamic>> _deliComList;
  late TextEditingController _deliDateController;
  final TextEditingController _mngrNmController = TextEditingController();
  final TextEditingController _mngrPhoneController = TextEditingController();
  final TextEditingController _carNoController = TextEditingController();
  final TextEditingController _deliFeeController = TextEditingController();
  final TextEditingController _invcNoController = TextEditingController();
  final TextEditingController _sAddrController = TextEditingController();
  final TextEditingController _sAddrDtlController = TextEditingController();

  final TextEditingController _eAddrController = TextEditingController();
  final TextEditingController _eAddrDtlController = TextEditingController();

  final FocusNode _sAddrDtlFocusNode = FocusNode();
  final FocusNode _eAddrDtlFocusNode = FocusNode();

  final DeliService _deliService = DeliService();
  final CommonService _commonService = CommonService();

  List<Map<String, dynamic>> _partnerList = [];

  bool get _enabled => _selectedOwnDeliComKey == '99';

  String? _selectedOwnYn;
  String? _selecteDeliCom;

  final Map<String, String> _ownYnMap = {'자체배송': 'Y', '업체배송': 'N'};
  final Map<String, String> _deliComMap = {
    '롯데택배': 'lotte',
    'CJ대한통운': 'cj',
    '로젠택배': 'logen',
  };

  final Map<String, String> _telMap = {
    'lotte': '1588-2121',
    'cj': '1588-1255',
    'logen': '1588-9988',
  };

  @override
  void initState() {
    super.initState();
    _initDate();
    _initDeliComList();
    _initUserAddress();
    _initOutWhPartnerList();
  }

  @override
  void dispose() {
    _eAddrController.dispose();
    _eAddrDtlController.dispose();
    _eAddrDtlFocusNode.dispose();
    _sAddrDtlFocusNode.dispose();
    _deliDateController.dispose();
    _mngrNmController.dispose();
    _mngrPhoneController.dispose();
    _carNoController.dispose();
    _deliFeeController.dispose();
    _invcNoController.dispose();
    _sAddrController.dispose();
    _sAddrDtlController.dispose();
    super.dispose();
  }

  void _initDate() {
    final now = DateTime.now();
    _selectedDeliDate = now;
    _deliDateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(now),
    );
  }

  void _initDeliComList() {
    // 배송업체 리스트 (직접입력 옵션 포함)
    final providerList = context.read<AppStateProvider>().state.deliComList;
    _deliComList = [
      {'deliComId': '-1', 'deliComNm': '선택'},
      ...providerList,
      {'deliComId': '99', 'deliComNm': '직접입력'},
    ];
    _selectedOwnDeliComKey = _deliComList.first['deliComId'] as String;
  }

  void _initUserAddress() {
    // 로그인한 사용자 기본 주소
    final userState = context.read<UserProvider>().state;
    _sZipCd = userState.zipCd;
    _sAddr = userState.addr;
    _sAddrController.text = '[$_sZipCd] $_sAddr';
    _sAddrDtlController.text = userState.addrDtl;
  }

  Future<void> _initOutWhPartnerList() async {
    final respPartnerList = await _deliService.selectOutWhPartnerList();
    setState(() {
      _partnerList = [
        {'partnerCd': '-1', 'partnerNm': '선택'},
        ...respPartnerList,
      ];
      _selectedPartnerKey = _partnerList.first['partnerCd'];
    });
  }

  void _showManagerModal() async {
    final rst = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => const DeliComModal(),
    );

    if (rst != null) {
      if (mounted) {
        await _commonService.updateDeliComList(context);

        setState(() {
          final recallDeliComList = context
              .read<AppStateProvider>()
              .state
              .deliComList;
          _deliComList = [
            {'deliComId': '-1', 'deliComNm': '선택'},
            ...recallDeliComList,
            {'deliComId': '99', 'deliComNm': '직접입력'},
          ];
          final selectedDeliCom = _deliComList
              .where((d) => d['deliComNm'] == rst)
              .first;
          _selectedOwnDeliComKey = selectedDeliCom['deliComId'];
          _mngrNmController.text = selectedDeliCom['ownerNm'];
          _mngrPhoneController.text = selectedDeliCom['phone'];
        });
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await pickDate(
      context: context,
      initial: _selectedDeliDate ?? DateTime.now(),
      title: '배송일자',
    );

    if (picked != null) {
      setState(() {
        _selectedDeliDate = picked;
        _deliDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _submitNextRegDeliData() {
    // 0) 배송 종류 여부 체크
    if (_selectedOwnYn == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('업체배송 여부를 선택해주세요.')));
      return;
    }

    // 1) 운송장번호
    if (_selectedOwnYn == 'Y' && _invcNoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('송장번호를 입력해주세요.')));
      return;
    }

    // 2) 배송 요청일
    if (_deliDateController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('배송요청일을 선택해주세요.')));
      return;
    }

    // 3) 배송업체
    // 3-1-1) 자체 배송업체 확인
    if (_selectedOwnYn == 'Y' &&
        (_selectedOwnDeliComKey == null || _selectedOwnDeliComKey == '-1')) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('배송업체를 선택하거나 추가해주세요.')));
      return;
    }

    // 3-1-2) 배송 담당자 확인
    if (_selectedOwnYn == 'Y' && _mngrNmController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('배송 담당자를 입력해주세요.')));
      return;
    }

    // 3-1-3) 배송 담당자 전화번호 확인
    if (_selectedOwnYn == 'Y' && _mngrPhoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('담당자 전화번호를 입력해주세요.')));
      return;
    }

    // 3-1-4) 차량번호 확인
    if (_selectedOwnYn == 'Y' && _carNoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('차량번호를 입력해주세요.')));
      return;
    }

    // 3-1-2) 택배 업체 확인
    if (_selectedOwnYn == 'N' && _selecteDeliCom == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('배송업체를 선택해주세요.')));
      return;
    }

    // 5) 배송비
    if (_deliFeeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('배송비를 입력해주세요.')));
      return;
    }

    // 8) 출발지 주소
    if (_sAddrController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('출발지 주소를 선택해주세요.')));
      return;
    }
    if (_sAddrDtlController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('출발지 상세 주소를 입력해주세요.')));
      return;
    }

    if (_selectedPartnerKey == null || _selectedPartnerKey == '-1') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('판매처를 선택해주세요.')));
      return;
    }

    // 9) 도착지 주소
    if (_eAddrController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('도착지 주소를 선택해주세요.')));
      return;
    }
    if (_eAddrDtlController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('도착지 상세 주소를 입력해주세요.')));
      return;
    }

    final deliHMap = <String, dynamic>{};

    deliHMap['ownYn'] = _selectedOwnYn;
    deliHMap['invcNo'] = _invcNoController.text.trim();
    deliHMap['deliComId'] = _selectedOwnYn == 'Y'
        ? _selectedOwnDeliComKey
        : _selecteDeliCom;
    deliHMap['deliComNm'] = _selectedOwnYn == 'Y'
        ? _deliComList
                  .where((d) => d['deliComId'] == _selectedOwnDeliComKey)
                  .first['deliComNm'] ??
              ''
        : _deliComMap.entries
              .where((entry) => entry.value == _selecteDeliCom)
              .first
              .key;
    deliHMap['mngrNm'] = _mngrNmController.text.trim();
    deliHMap['mngrPhone'] = _mngrPhoneController.text.trim();
    deliHMap['deliDate'] = DateFormat('yyyy-MM-dd').format(_selectedDeliDate!);
    deliHMap['carNo'] = _carNoController.text.trim();
    deliHMap['deliFee'] = double.tryParse(
      _deliFeeController.text.trim().replaceAll(',', ''),
    );
    deliHMap['startZipCd'] = _sZipCd?.trim();
    deliHMap['startAddr'] = _sAddr?.trim();
    deliHMap['startAddrDtl'] = _sAddrDtlController.text.trim();
    deliHMap['partnerCd'] = _selectedPartnerKey;
    deliHMap['partnerNm'] = _partnerList
        .where((p) => p['partnerCd'] == _selectedPartnerKey)
        .first['partnerNm'];
    deliHMap['endZipCd'] = _eZipCd?.trim();
    deliHMap['endAddr'] = _eAddr?.trim();
    deliHMap['endAddrDtl'] = _eAddrDtlController.text.trim();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RegDeli2Screen(deliHMap: deliHMap),
        settings: const RouteSettings(name: 'regDeliDtl'),
      ),
    );
  }

  // String _generateInvoiceNumber() {
  //   final random = Random();

  //   // 11자리 랜덤 숫자 생성
  //   String randomDigits = '';
  //   for (int i = 0; i < 11; i++) {
  //     randomDigits += random.nextInt(10).toString();
  //   }

  //   // 11자리 숫자를 정수로 변환하여 mod 7 계산
  //   int checkDigit = int.parse(randomDigits) % 7;

  //   // 11자리 + 체크디지트 반환
  //   return randomDigits + checkDigit.toString();
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: const MobileAppBar(
        title: '배송 등록',
        showSearch: false,
        showBasket: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDropdownMenu(
              map: _ownYnMap,
              selectedValue: _selectedOwnYn,
              hint: '배송여부',
              onChanged: (val) {
                setState(() {
                  _selectedOwnYn = val;

                  // 공통 초기화
                  _deliFeeController.clear();
                  _mngrNmController.clear();
                  _mngrPhoneController.clear();

                  // 업체배송으로 변경 시
                  if (_selectedOwnYn == 'N') {
                    // 업체배송 관련 필드 초기화
                    _selecteDeliCom = null;
                    // 자체배송 관련 필드 초기화
                    _selectedOwnDeliComKey =
                        _deliComList.first['deliComId'] as String;
                    _carNoController.clear();
                  }
                  // 자체배송으로 변경 시
                  else if (_selectedOwnYn == 'Y') {
                    // 업체배송 관련 필드 초기화
                    _selecteDeliCom = null;
                    // 자체배송 필드는 기본값으로 설정
                    _selectedOwnDeliComKey =
                        _deliComList.first['deliComId'] as String;
                  }
                });
              },
            ),
            if (_selectedOwnYn == 'Y') ...[
              SizedBox(height: 10),
              CustomTextField(
                controller: _invcNoController,
                hintText: '운송장번호',
                enabled: _selectedOwnYn != 'N',
              ),
              const SizedBox(height: 10),
              _buildDatePicker(),
            ],

            if (_selectedOwnYn != null) ...[
              const SizedBox(height: 30),
              const Text(
                '배송정보',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
            ],
            if (_selectedOwnYn == 'Y')
              _buildOwnDeliverySection()
            else if (_selectedOwnYn == 'N')
              _buildThirdPartyDeliverySection()
            else
              ...[],
            if (_selectedOwnYn != null) ...[
              const SizedBox(height: 10),
              CustomTextField(
                controller: _deliFeeController,
                enabled: _selectedOwnYn == 'Y',
                hintText: '배송비',
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  ThousandsFormatter(),
                ],
                keyboardType: TextInputType.number,
              ),
            ],
            const SizedBox(height: 30),
            const Text(
              '출발',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildAddrPicker(
              controller: _sAddrController,
              hintText: '출발지 주소',
              onTap: () async {
                final juso = await Navigator.push<Juso>(
                  context,
                  MaterialPageRoute(builder: (_) => SearchAddrScreen()),
                );
                if (juso != null) {
                  _sZipCd = juso.zipNo;
                  _sAddr = juso.roadAddr;
                  _sAddrController.text = '[$_sZipCd] $_sAddr';
                  _sAddrDtlFocusNode.requestFocus();
                }
              },
            ),
            const SizedBox(height: 10),
            CustomTextField(
              focusNode: _sAddrDtlFocusNode,
              controller: _sAddrDtlController,
              hintText: '출발지 상세 주소',
            ),
            const SizedBox(height: 20),
            const Text(
              '도착',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            _buildDropdownWithPartner(),
            const SizedBox(height: 10),
            _buildAddrPicker(
              controller: _eAddrController,
              hintText: '도착지 주소',
              onTap: () async {
                final juso = await Navigator.push<Juso>(
                  context,
                  MaterialPageRoute(builder: (_) => SearchAddrScreen()),
                );
                if (juso != null) {
                  _eZipCd = juso.zipNo;
                  _eAddr = juso.roadAddr;
                  _eAddrController.text = '[$_eZipCd] $_eAddr';
                  _eAddrDtlFocusNode.requestFocus();
                }
              },
            ),
            const SizedBox(height: 10),
            CustomTextField(
              focusNode: _eAddrDtlFocusNode,
              controller: _eAddrDtlController,
              hintText: '도착지 상세 주소',
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                onPressed: _submitNextRegDeliData,
                child: const Text('출고 품목 선택'),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }

  Widget _buildThirdPartyDeliverySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDropdownMenu(
          map: _deliComMap,
          selectedValue: _selecteDeliCom,
          hint: '택배업체',
          onChanged: (val) {
            setState(() {
              _selecteDeliCom = val;
              _deliFeeController.text = formatCurrency(2500);
              final deliComNm = _deliComMap.entries
                  .where((entry) => entry.value == val)
                  .first
                  .key;

              final deliTel = _telMap[val];
              _mngrNmController.text = deliComNm;
              _mngrPhoneController.text = deliTel ?? '';
            });
          },
        ),
      ],
    );
  }

  Widget _buildOwnDeliverySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDropdownWithButton(),
        const SizedBox(height: 10),
        CustomTextField(
          controller: _mngrNmController,
          hintText: '배송 담당자',
          enabled: _enabled,
        ),
        const SizedBox(height: 10),
        CustomTextField(
          controller: _mngrPhoneController,
          hintText: '담당자 전화번호',
          enabled: _enabled,
          inputFormatters: [PhoneNumberFormatter()],
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 10),
        CustomTextField(controller: _carNoController, hintText: '차량번호'),
      ],
    );
  }

  Widget _buildDropdownMenu<T>({
    required Map<String, T> map,
    T? selectedValue,
    String? hint,
    Function(T? val)? onChanged,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey),
      ),
      child: DropdownButtonFormField<T>(
        decoration: const InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
        dropdownColor: Colors.white,
        value: selectedValue,
        isExpanded: true,
        hint: hint != null ? Text(hint) : null,
        items: map.entries
            .map(
              (e) => DropdownMenuItem<T>(
                value: e.value, // value를 실제 값으로
                child: Text(e.key), // key를 표시 텍스트로
              ),
            )
            .toList(),
        onChanged:
            onChanged ??
            (val) {
              setState(() {
                selectedValue = val;
              });
            },
      ),
    );
  }

  Container _buildDatePicker() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey),
      ),
      child: TextField(
        controller: _deliDateController,
        textAlignVertical: TextAlignVertical.center,
        decoration: const InputDecoration(
          border: InputBorder.none,
          suffixIcon: Icon(Icons.calendar_today, color: Colors.green),
        ),
        readOnly: true,
        onTap: _pickDate,
      ),
    );
  }

  /// 드롭다운 + 버튼 위젯
  Widget _buildDropdownWithButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey),
      ),
      child: Row(
        children: [
          // 1) 드롭다운
          Expanded(
            child: DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
              dropdownColor: Colors.white,
              value: _selectedOwnDeliComKey,
              isExpanded: true,
              items: _deliComList.map((com) {
                return DropdownMenuItem<String>(
                  value: com['deliComId'] as String,
                  child: Text(com['deliComNm'] as String),
                );
              }).toList(),
              onChanged: (newKey) {
                setState(() {
                  _selectedOwnDeliComKey = newKey;
                  final selectedDeliCom = _deliComList
                      .where((d) => d['deliComId'] == newKey)
                      .first;
                  _mngrNmController.text = selectedDeliCom['ownerNm'] ?? '';
                  _mngrPhoneController.text = selectedDeliCom['phone'] ?? '';
                });
              },
            ),
          ),

          // 2) 버튼
          IconButton(
            style: IconButton.styleFrom(
              iconSize: 30,
              foregroundColor: Colors.green,
            ),
            icon: const Icon(Icons.add),
            onPressed: _showManagerModal,
          ),
        ],
      ),
    );
  }

  /// 드롭다운 + 버튼 위젯
  Widget _buildDropdownWithPartner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey),
      ),
      child: DropdownButtonFormField<String>(
        decoration: const InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
        dropdownColor: Colors.white,
        value: _selectedPartnerKey,
        isExpanded: true,
        items: _partnerList.map((partner) {
          return DropdownMenuItem<String>(
            value: partner['partnerCd'],
            child: Text(partner['partnerNm']),
          );
        }).toList(),
        onChanged: (newKey) {
          final selectedPartner = _partnerList
              .where((p) => (p['partnerCd'] as String?) == newKey)
              .first;
          setState(() {
            _selectedPartnerKey = newKey;
            _eZipCd = selectedPartner['zipCd'];
            _eAddr = selectedPartner['addr'];
            String zipCdStr =
                selectedPartner['zipCd'] == null ||
                    selectedPartner['zipCd'] != null &&
                        (selectedPartner['zipCd'] as String).isEmpty
                ? ''
                : '[${selectedPartner['zipCd']}] ';
            String addrStr =
                selectedPartner['addr'] == null ||
                    selectedPartner['addr'] != null &&
                        (selectedPartner['addr'] as String).isEmpty
                ? ''
                : selectedPartner['addr'];
            _eAddrController.text = '$zipCdStr$addrStr';
            _eAddrDtlController.text =
                selectedPartner['addrDtl'] as String? ?? '';
          });
        },
      ),
    );
  }

  Container _buildAddrPicker({
    required TextEditingController controller,
    String? hintText,
    VoidCallback? onTap,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey),
      ),
      child: TextField(
        controller: controller,
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          hintText: hintText,
          border: InputBorder.none,
          suffixIcon: const Icon(Icons.pin_drop, color: Colors.green, size: 28),
          contentPadding: EdgeInsets.zero,
          isDense: true,
        ),
        readOnly: true,
        onTap: onTap,
      ),
    );
  }
}

class DeliComModal extends StatefulWidget {
  const DeliComModal({super.key});

  @override
  State<DeliComModal> createState() => _DeliComModalState();
}

class _DeliComModalState extends State<DeliComModal> {
  final _deliComNmCtrl = TextEditingController();
  final _mngrNmCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  String? _selectedDiv;
  String? _errorMsg;
  bool _isSaving = false;
  final DeliService _deliService = DeliService();

  List<ComCode> _deliComDivList = [];

  @override
  void initState() {
    super.initState();
    _initDeliComDivList();
  }

  @override
  void dispose() {
    _mngrNmCtrl.dispose();
    _deliComNmCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _initDeliComDivList() {
    // 배송업체 구분 리스트 (division)
    final respDeliComDivList =
        context.read<AppStateProvider>().state.comCodes['deliComDiv'] ?? [];
    _deliComDivList = [
      const ComCode(key: '-1', name: '선택'),
      ...respDeliComDivList,
    ];

    _selectedDiv = _deliComDivList.first.key;
  }

  Future<void> _trySave() async {
    if (_isSaving) return;

    // 입력 검증
    if (_deliComNmCtrl.text.isEmpty) {
      setState(() => _errorMsg = '업체명을 입력해주세요.');
      return;
    }
    if (_selectedDiv == null || _selectedDiv == '-1') {
      setState(() => _errorMsg = '유형을 선택해주세요.');
      return;
    }
    if (_mngrNmCtrl.text.isEmpty) {
      setState(() => _errorMsg = '담당자명을 입력해주세요.');
      return;
    }
    if (_phoneCtrl.text.isEmpty) {
      setState(() => _errorMsg = '전화번호를 입력해주세요.');
      return;
    }

    setState(() {
      _errorMsg = null;
      _isSaving = true;
    });

    try {
      await _deliService.saveDeliCom(
        deliComNm: _deliComNmCtrl.text.trim(),
        deliComDiv: _selectedDiv!,
        ownerNm: _mngrNmCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
      );

      if (mounted) {
        Navigator.of(context).pop<String>(_deliComNmCtrl.text.trim());
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('배송업체를 추가하였습니다.')));
      }
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop<String>();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('배송업체를 추가 작업 중 에러 발생하였습니다.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildModalDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey),
      ),
      child: DropdownButtonFormField<String>(
        decoration: const InputDecoration(
          border: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
        dropdownColor: Colors.white,
        value: _selectedDiv,
        isExpanded: true,
        items: _deliComDivList.map((com) {
          return DropdownMenuItem<String>(
            value: com.key,
            child: Text(com.name),
          );
        }).toList(),
        onChanged: (newKey) {
          setState(() {
            _selectedDiv = newKey;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 헤더
          Container(
            height: 50,
            decoration: const BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: const Text(
              '배송 담당자 정보 입력',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '업체명',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(
                      width: 300,
                      child: CustomTextField(
                        hintText: '배송업체명',
                        controller: _deliComNmCtrl,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '유형',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 300, child: _buildModalDropdown()),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '담당자명',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(
                      width: 300,
                      child: CustomTextField(
                        hintText: '담당자명',
                        controller: _mngrNmCtrl,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '연락처',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(
                      width: 300,
                      child: CustomTextField(
                        hintText: '연락처',
                        controller: _phoneCtrl,
                        inputFormatters: [PhoneNumberFormatter()],
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_errorMsg != null)
                  Text(_errorMsg!, style: const TextStyle(color: Colors.red)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _trySave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('저장'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
