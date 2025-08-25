import 'dart:async';

import 'package:aetteullo_idst/formatter/formatter.dart';
import 'package:aetteullo_idst/service/auction_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/card/auction_card.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:aetteullo_idst/widget/nodata/no_data.dart';
import 'package:aetteullo_idst/widget/textfield/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AuctionScreen extends StatefulWidget {
  const AuctionScreen({super.key});

  @override
  State<AuctionScreen> createState() => _AuctionScreenState();
}

class _AuctionScreenState extends State<AuctionScreen> {
  bool _isLoading = false;
  var _items = <Map<String, dynamic>>[];
  var _vPtnrMap = <String, String>{};
  final _auctionService = AuctionService();
  final TextEditingController _itemNmCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadAuctionItems();
    _loadVPtnrMap();
  }

  @override
  void dispose() {
    _itemNmCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadAuctionItems() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final rawList = await _auctionService.selectAuctionItemList(
        itemNm: _itemNmCtrl.text.trim(),
      );
      setState(() {
        _items = rawList;
      });
    } on Exception catch (e) {
      debugPrint('err: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('데이터 로딩 중 에러가 발생하였습니다.')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadVPtnrMap() async {
    final rawMap = await _auctionService.selectVPtnrMap(actnYn: 'Y');
    setState(() {
      _vPtnrMap = {'-1': '선택', ...rawMap, '9999': '직접입력'};
    });
  }

  void _showAuctionModal({required Map<String, dynamic> item}) async {
    final rst = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => AuctionModal(
        itemId: item['itemId'],
        itemNm: item['itemNm'],
        rmnQty: item['rmnQty'],
        vPtnrMap: _vPtnrMap,
      ),
    );
    if (rst != null && rst) {
      setState(() {
        _items.removeWhere(
          (i) => (i['itemId'] as int) == (item['itemId'] as int),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(
        title: '경매',
        showBasket: false,
        showSearch: false,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Builder(
          builder: (context) {
            if (_isLoading) {
              return Center(child: CircularProgressIndicator());
            }

            if (_items.isEmpty) {
              return NoData();
            }

            return Column(
              children: [
                Expanded(
                  child: GridView.builder(
                    itemCount: _items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                          childAspectRatio: 0.65,
                        ),
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return AuctionCard(
                        itemNm: item['itemNm'],
                        unitNm: item['unitNm'],
                        qty: item['rmnQty'] as double? ?? 0.0,
                        mnfct: item['mnfct'],
                        origin: item['origin'],
                        image: item['image1'],
                        onPressed: () => _showAuctionModal(item: item),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }
}

class AuctionModal extends StatefulWidget {
  final int itemId;
  final String itemNm;
  final double rmnQty;
  final Map<String, String> vPtnrMap;
  const AuctionModal({
    super.key,
    required this.vPtnrMap,
    required this.itemId,
    required this.itemNm,
    required this.rmnQty,
  });

  @override
  State<AuctionModal> createState() => _AuctionModalState();
}

class _AuctionModalState extends State<AuctionModal> {
  final _vPtnrNmCtrl = TextEditingController();
  final _amntCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController();
  final _auctionService = AuctionService();

  Map<String, String> _vPtnrMap = {};
  String? _selectedVPtnrKey;
  String? _errorMsg;
  bool _isLoading = false;

  // 수정된 _isEntered getter
  bool get _isEntered {
    // 기본 필드 검증
    if (_qtyCtrl.text.isEmpty || _amntCtrl.text.isEmpty) {
      return false;
    }

    // 수량 검증 (null 체크 추가)
    final qty = double.tryParse(_qtyCtrl.text.trim());
    if (qty == null || qty < widget.rmnQty) {
      return false;
    }

    // 업체 선택 검증
    if (_selectedVPtnrKey == null || _selectedVPtnrKey == '-1') {
      return false;
    }

    // 구매처명 검증 - 직접입력일 때만 텍스트 필드 검사
    if (_selectedVPtnrKey == '9999') {
      return _vPtnrNmCtrl.text.trim().isNotEmpty;
    } else {
      // 기존 업체 선택 시 구매처명은 자동으로 설정되므로 검사 불필요
      return true;
    }
  }

  @override
  void initState() {
    super.initState();
    _vPtnrMap = widget.vPtnrMap;
    _selectedVPtnrKey = '-1';
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _vPtnrNmCtrl.dispose();
    _amntCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitAuction() async {
    if (_isLoading) return;
    if (!_isEntered) return;
    _isLoading = true;

    try {
      final vPtnrId =
          _selectedVPtnrKey == '-1' ||
              _selectedVPtnrKey == null ||
              (_selectedVPtnrKey != null && _selectedVPtnrKey!.trim().isEmpty)
          ? null
          : _selectedVPtnrKey;
      final vPtnrNm = _vPtnrNmCtrl.text.trim();
      final itemId = widget.itemId;
      final qty = double.tryParse(_qtyCtrl.text.trim());
      final amnt = double.tryParse(_amntCtrl.text.trim().replaceAll(',', ''));
      final price = (amnt! / qty!).toInt().toDouble();

      await _auctionService.submitAuction(
        itemId: itemId,
        qty: qty,
        price: price,
        vPtnrId: vPtnrId,
        vPtnrNm: vPtnrNm,
      );
      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${widget.itemNm}를(을) 구매하였습니다.')),
        );
      }
    } on Exception catch (e) {
      debugPrint('$e');
      setState(() {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('경매 구매하기 중에 에러가 발생하였습니다.')),
        );
      });
    } finally {
      _isLoading = false;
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
        value: _selectedVPtnrKey,
        isExpanded: true,
        items: _vPtnrMap.entries.map((entry) {
          return DropdownMenuItem<String>(
            value: entry.key,
            child: Text(entry.value),
          );
        }).toList(),
        onChanged: (newKey) {
          setState(() {
            _selectedVPtnrKey = newKey;
            if (_selectedVPtnrKey != '9999') {
              if (_selectedVPtnrKey == '-1') {
                _vPtnrNmCtrl.text = '';
              } else {
                _vPtnrNmCtrl.text = _vPtnrMap[newKey]!;
                _qtyCtrl.text = widget.rmnQty.toInt().toString();
              }
            } else {
              _vPtnrNmCtrl.text = '';
            }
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
              '구매하기',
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '품목명: ${widget.itemNm}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      '/',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '수량: ${(widget.rmnQty as num).toInt()}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(
                      width: 80,
                      child: Text(
                        '경매 구매처',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Flexible(child: _buildModalDropdown()),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(
                      width: 80,
                      child: Text(
                        '구매처명',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Flexible(
                      child: CustomTextField(
                        hintText: '구매처명',
                        controller: _vPtnrNmCtrl,
                        enabled: _selectedVPtnrKey == '9999',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(
                      width: 80,
                      child: Text(
                        '구매 금액',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Flexible(
                      child: CustomTextField(
                        hintText: '구매 금액',
                        controller: _amntCtrl,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          ThousandsFormatter(),
                        ],
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(
                      width: 80,
                      child: Text(
                        '구매 수량',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Flexible(
                      child: CustomTextField(
                        hintText: '구매 수량',
                        controller: _qtyCtrl,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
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
                    onPressed: _isEntered ? _submitAuction : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                    ),
                    child: _isLoading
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
