import 'package:aetteullo_idst/formatter/formatter.dart';
import 'package:aetteullo_idst/service/stck_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/card/stck_card.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class StckScreen extends StatefulWidget {
  const StckScreen({super.key});

  @override
  State<StckScreen> createState() => _StckScreenState();
}

class _StckScreenState extends State<StckScreen> {
  List<String> _selectKeywords = [];
  List<Map<String, dynamic>> _stckList = [];
  final StckService _stckService = StckService();

  @override
  void initState() {
    super.initState();
    _loadStckList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  // void _showStckItemEditModal({required Map<String, dynamic> stckMap}) {
  //   DateTime? parseProdDate = parseYyyyMMdd(stckMap['prodDate']);
  //   DateTime? parseExpDate = parseYyyyMMdd(stckMap['expDate']);

  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  //     ),
  //     builder: (context) {
  //       // 1) 키보드 높이만큼 위쪽에 패딩을 주어 밀려 올라오도록 함
  //       // 2) maxHeight를 지정해 모달이 화면 전체를 덮지 않게 함
  //       return Padding(
  //         padding: EdgeInsets.only(
  //           bottom: MediaQuery.of(context).viewInsets.bottom,
  //         ),
  //         child: ConstrainedBox(
  //           constraints: BoxConstraints(
  //             maxHeight: MediaQuery.of(context).size.height * 0.8,
  //           ),
  //           child: StckItemEditModalContent(
  //             initialPrice: stckMap['price'],
  //             itemNm: stckMap['itemNm'],
  //             whNm: stckMap['whNm'],
  //             unitNm: stckMap['unitNm'],
  //             initialProdDate: parseProdDate!,
  //             initialExpDate: parseExpDate!,
  //             initialQuantity: stckMap['stckQty'],
  //             // 네 가지 값을 한 번에
  //             onApply:
  //                 (
  //                   double newQty,
  //                   double newPrice,
  //                   DateTime newProd,
  //                   DateTime newExp,
  //                 ) {
  //                   _stckService.updateStckData(
  //                     stckNo: stckMap['stckNo'],
  //                     price: newPrice,
  //                     stckQty: newQty,
  //                     prodDate: newProd,
  //                     expDate: newExp,
  //                   );
  //                   setState(() {
  //                     stckMap['stckQty'] = newQty;
  //                     stckMap['price'] = newPrice;
  //                     // 원본 포맷(yyyyMMdd) 으로 다시 변환
  //                     stckMap['prodDate'] = DateFormat(
  //                       'yyyyMMdd',
  //                     ).format(newProd);
  //                     stckMap['expDate'] = DateFormat(
  //                       'yyyyMMdd',
  //                     ).format(newExp);
  //                   });
  //                 },
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  Future<void> _loadStckList() async {
    try {
      // 선택된 날짜(_selectedDate)를 soDate 파라미터로 넘깁니다.
      _stckList = await _stckService.getStckTotalList(
        itemNmList: _selectKeywords,
      );
      setState(() {});
    } catch (e) {
      debugPrint('Error fetching SO list: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('재고 데이터를 가져오는 중에 에러가 발생했습니다.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(title: '재고관리', showBasket: false),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── 상단 단일 날짜 필터 바 ───────────────────
            SearchFilterBar(
              onRemove: (String keyword) {
                _selectKeywords = _selectKeywords
                    .where((kw) => kw != keyword)
                    .toList();
                _loadStckList();
              },
              onSearch: (List<String> keywords) {
                _selectKeywords = keywords;
                _loadStckList();
              },
            ),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.6,
                  crossAxisSpacing: 8,
                ),
                itemCount: _stckList.length,
                itemBuilder: (context, index) {
                  final stckMap = _stckList[index];
                  return StckCard(
                    itemNm: stckMap['itemNm'],
                    image: stckMap['image1'],
                    expDate: stckMap['expDate'],
                    prodDate: stckMap['prodDate'],
                    stckQty: stckMap['stckQty'],
                    price: stckMap['price'],
                    unitNm: stckMap['unitNm'],
                    whNm: stckMap['whNm'],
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

class StckItemEditModalContent extends StatefulWidget {
  final String itemNm;
  final String unitNm;
  final String whNm;
  final double initialPrice;
  final DateTime initialProdDate;
  final DateTime initialExpDate;
  final double initialQuantity;
  final void Function(double, double, DateTime, DateTime) onApply;

  const StckItemEditModalContent({
    super.key,
    required this.onApply,
    required this.itemNm,
    required this.unitNm,
    required this.whNm,
    required this.initialProdDate,
    required this.initialExpDate,
    required this.initialPrice,
    required this.initialQuantity,
  });

  @override
  State<StckItemEditModalContent> createState() =>
      _StckItemEditModalContentState();
}

class _StckItemEditModalContentState extends State<StckItemEditModalContent> {
  static const Color flatGreen = Color(0xFF00B14F);

  late TextEditingController _priceController;
  late TextEditingController _qtyController;
  late TextEditingController _prodDateController;
  late TextEditingController _expDateController;

  late DateTime _selectedProdDate;
  late DateTime _selectedExpDate;

  late bool _isLoading;

  @override
  void initState() {
    super.initState();
    _isLoading = false;
    _selectedProdDate = widget.initialProdDate;
    _selectedExpDate = widget.initialExpDate;

    _qtyController = TextEditingController(
      text: widget.initialQuantity.toInt().toString(),
    );
    _priceController = TextEditingController(
      text: NumberFormat.decimalPattern().format(widget.initialPrice.toInt()),
    );
    _prodDateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(_selectedProdDate),
    );
    _expDateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(_selectedExpDate),
    );
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _priceController.dispose();
    _prodDateController.dispose();
    _expDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final modalHeight = MediaQuery.of(context).size.height * 0.5;
    return SafeArea(
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: Container(
          height: modalHeight,
          color: Colors.white,
          child: Column(
            children: [
              // ───────── 헤더 ─────────
              Container(
                height: 56,
                color: flatGreen,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Text(
                      '재고 상세',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1),

              // ───────── 스크롤 가능 본문 ─────────
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 아이템명/단위
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.itemNm,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: flatGreen,
                            ),
                          ),
                          Text(
                            '단위: ${widget.unitNm}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),

                      // 단가 입력
                      TextField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          ThousandsFormatter(),
                        ],
                        decoration: const InputDecoration(
                          labelText: '단가',
                          border: OutlineInputBorder(),
                          suffixText: '원',
                        ),
                      ),
                      const SizedBox(height: 10),

                      // 수량 입력
                      TextField(
                        controller: _qtyController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: '수량',
                          border: OutlineInputBorder(),
                          suffixText: '개',
                        ),
                      ),

                      const SizedBox(height: 10),
                      // ── 생산일자 ──
                      Row(
                        children: [
                          // 생산일자
                          Expanded(
                            child: TextField(
                              controller: _prodDateController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(8),
                                DateInputFormatter(),
                              ],
                              decoration: InputDecoration(
                                labelText: '생산일자',
                                hintText: 'YYYY-MM-DD',
                                border: const OutlineInputBorder(),
                                suffixIcon: _prodDateController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          _prodDateController.clear();
                                        },
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          // 유통기한
                          Expanded(
                            child: TextField(
                              controller: _expDateController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(8),
                                DateInputFormatter(),
                              ],
                              decoration: InputDecoration(
                                labelText: '유통기한',
                                hintText: 'YYYY-MM-DD',
                                border: const OutlineInputBorder(),
                                suffixIcon: _expDateController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          _expDateController.clear();
                                        },
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ───────── 적용/취소 버튼 ─────────
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 50,
                  vertical: 12,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: flatGreen,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      if (_isLoading) return;
                      setState(() {
                        _isLoading = true;
                      });
                      // 1) 길이/포맷 검증
                      try {
                        final pText = _priceController.text.replaceAll(',', '');
                        final qText = _qtyController.text;
                        final prodText = _prodDateController.text;
                        final expText = _expDateController.text;
                        if (pText.isEmpty ||
                            qText.isEmpty ||
                            prodText.length != 10 ||
                            expText.length != 10) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('모든 값을 정확히 입력하세요')),
                          );
                          return;
                        }

                        // 2) 파싱
                        final newPrice = int.parse(pText).toDouble();
                        final newQty = int.parse(qText).toDouble();
                        final newProd = DateFormat(
                          'yyyy-MM-dd',
                        ).parse(prodText);
                        final newExp = DateFormat('yyyy-MM-dd').parse(expText);

                        // 3) 콜백 & 닫기
                        Navigator.pop(context);
                        widget.onApply(newQty, newPrice, newProd, newExp);
                      } finally {
                        setState(() {
                          _isLoading = false;
                        });
                      }
                    },
                    child: const Text('적용'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 상단에 검색 다이얼로그를 띄워 결과를 Chip으로 표시하는 필터 바
/// onSearch: 다이얼로그에서 쉼표 입력 후 키워드를 리스트로 반환
/// onRemove: mobile Chip 삭제 시 해당 키워드를 반환
class SearchFilterBar extends StatefulWidget {
  final ValueChanged<List<String>> onSearch;
  final ValueChanged<String> onRemove;

  const SearchFilterBar({
    super.key,
    required this.onSearch,
    required this.onRemove,
  });

  @override
  State<SearchFilterBar> createState() => _SearchFilterBarState();
}

class _SearchFilterBarState extends State<SearchFilterBar> {
  List<String> _keywords = [];

  Future<void> _openKeywordDialog() async {
    final result = await showDialog<List<String>>(
      context: context,
      builder: (_) => const Dialog(
        backgroundColor: Colors.white,
        insetPadding: EdgeInsets.all(16),
        child: _KeywordDialog(),
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() {
        _keywords = result;
      });
      widget.onSearch(_keywords);
    }
  }

  void _removeKeyword(String kw) {
    setState(() {
      _keywords.remove(kw);
    });
    widget.onRemove(kw);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          if (_keywords.isNotEmpty)
            Expanded(
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _keywords.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, idx) {
                  final kw = _keywords[idx];
                  return Chip(
                    backgroundColor: Colors.white,
                    label: Text(kw),
                    onDeleted: () => _removeKeyword(kw),
                  );
                },
              ),
            )
          else
            const Spacer(),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _openKeywordDialog,
          ),
        ],
      ),
    );
  }
}

/// 다이얼로그: 쉼표 구분으로 키워드를 입력하고, Enter 시 분리하여 반환
class _KeywordDialog extends StatefulWidget {
  const _KeywordDialog();

  @override
  State<_KeywordDialog> createState() => _KeywordDialogState();
}

class _KeywordDialogState extends State<_KeywordDialog> {
  final TextEditingController _controller = TextEditingController();

  void _submit(String text) {
    final parts = text.split(',');
    final List<String> result = [];
    for (var part in parts) {
      final kw = part.trim();
      if (kw.isNotEmpty && !result.contains(kw)) {
        result.add(kw);
      }
    }
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        controller: _controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: '쉼표로 키워드를 구분하고 Enter를 누르세요',
        ),
        onSubmitted: _submit,
      ),
    );
  }
}
