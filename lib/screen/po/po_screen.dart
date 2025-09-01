import 'dart:math';

import 'package:aetteullo_idst/observer/route_observer.dart';
import 'package:aetteullo_idst/provider/app_state_provider.dart';
import 'package:aetteullo_idst/screen/po/submit_po_screen.dart';
import 'package:aetteullo_idst/service/po_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/card/item_control_card.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:aetteullo_idst/widget/textfield/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PoScreen extends StatefulWidget {
  const PoScreen({super.key});

  @override
  State<PoScreen> createState() => _PoScreenState();
}

class _PoScreenState extends State<PoScreen> with RouteAware {
  static const double _priceRangeMinValue = 0;
  static const double _priceRangeMaxValue = 100000;
  bool _isLoading = false;

  double minPrice = _priceRangeMinValue;
  double maxPrice = _priceRangeMaxValue;
  late RangeValues _selectedPriceRange;

  final PoService _poService = PoService();
  List<Map<String, dynamic>> _items = [];
  List<String> _selectedCategories = [];
  List<Map<String, String>> _selectedDivs = [];
  List<String> _selectedPartnerNms = [];

  final Map<int, GlobalKey<ItemControlCardState>> _itemKeys = {};

  List<Map<String, dynamic>> get selectedItems =>
      _items.where((item) => item['selected'] == true).toList();

  static const double _orderSheetHeight = 60.0;

  // ➋ bottomSheet 에 들어갈 버튼 영역을 widget 메서드로 분리
  Widget _buildRegOrderSheet() {
    return SizedBox(
      height: _orderSheetHeight,
      width: double.infinity,
      child: Material(
        elevation: 8,
        color: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              // 선택된 아이템 수
              Text(
                '선택된 품목 ${selectedItems.length}개',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: selectedItems.isEmpty
                    ? null
                    : () {
                        // 발주 등록 로직
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                SubmitPoScreen(poItems: selectedItems),
                          ),
                        );
                      },
                child: const Text('발주 등록'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _selectedPriceRange = RangeValues(minPrice, maxPrice);
    _loadItems();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context) as PageRoute<dynamic>);
  }

  @override
  void didPopNext() {
    _resetAllItems();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  Future<void> _loadItems() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
    });
    try {
      var items = await _poService.selectPoItemList(
        partnerNm: _selectedPartnerNms.isEmpty
            ? null
            : _selectedPartnerNms.first,
        divs: _selectedDivs.isEmpty
            ? null
            : _selectedDivs.map((t) => t['key']!).toList(),
        mainCategories: _selectedCategories.isEmpty
            ? null
            : _selectedCategories,
        minPrice: _selectedPriceRange.start,
        maxPrice: _selectedPriceRange.end,
      );
      items = items.map((i) => {...i, 'selected': false, 'qty': 0.0}).toList();
      if (!mounted) return;
      setState(() {
        _items = items;
        _itemKeys.clear();
        for (int i = 0; i < _items.length; i++) {
          _itemKeys[i] = GlobalKey<ItemControlCardState>();
        }
      });
    } catch (e) {
      debugPrint('OrderScreen._loadItems error: $e');
      if (!mounted) return;
      setState(() => _items = []);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('아이템을 불러오는 중에 에러가 발생했습니다.')));
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _onFiltersUpdated({
    required String? partnerNm,
    required List<String> categories,
    required RangeValues priceRange,
    required List<Map<String, String>> selectedDivs,
  }) {
    setState(() {
      if (partnerNm != null && partnerNm.trim().isNotEmpty) {
        _selectedPartnerNms = [partnerNm];
      }
      _selectedCategories = categories;
      _selectedPriceRange = priceRange;
      _selectedDivs = selectedDivs;
      minPrice = priceRange.start;
      maxPrice = priceRange.end;
    });
    _loadItems(); // 필터 적용해서 재조회
  }

  void _onRemoveFilter(String label) async {
    const asciiTilde = '~';
    final priceLabel = () {
      if (minPrice == _priceRangeMinValue && maxPrice == _priceRangeMaxValue) {
        return null;
      } else if (minPrice == _priceRangeMinValue) {
        return '$asciiTilde ${maxPrice.toInt()}';
      } else if (maxPrice == _priceRangeMaxValue) {
        return '${minPrice.toInt()} $asciiTilde';
      }
      return '${minPrice.toInt()} $asciiTilde ${maxPrice.toInt()}';
    }();

    if (priceLabel != null && label == priceLabel) {
      setState(() {
        minPrice = _priceRangeMinValue;
        maxPrice = _priceRangeMaxValue;
        _selectedPriceRange = RangeValues(minPrice, maxPrice);
      });
    } else {
      setState(() {
        _selectedPartnerNms.remove(label);
        _selectedCategories.remove(label);
        _selectedDivs.removeWhere((m) => m['key'] == label);
      });
    }
    await _loadItems();
  }

  Future<void> _showFilterModal() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FilterModal(
        initialCategories: _selectedCategories,
        initialPriceRange: _selectedPriceRange,
        priceMin: _priceRangeMinValue,
        priceMax: _priceRangeMaxValue,
      ),
    );
    if (result != null) {
      _onFiltersUpdated(
        partnerNm: result['partnerNm'] as String?,
        categories: List<String>.from(result['categories'] as List),
        priceRange: result['priceRange'] as RangeValues,
        selectedDivs: result['divs'],
      );
    }
  }

  /// 화면 상단의 필터 바를 그려주는 위젯 메서드
  Widget _buildFilterBar() {
    // 선택된 카테고리 + 가격 레이블 합치기
    final display = [
      ..._selectedCategories,
      ..._selectedDivs,
      ..._selectedPartnerNms,
    ];
    if (_selectedPriceRange.start > _priceRangeMinValue ||
        _selectedPriceRange.end < _priceRangeMaxValue) {
      final label = _selectedPriceRange.start == _priceRangeMinValue
          ? '~ ${_selectedPriceRange.end.toInt()}'
          : _selectedPriceRange.end == _priceRangeMaxValue
          ? '${_selectedPriceRange.start.toInt()} ~'
          : '${_selectedPriceRange.start.toInt()} ~ ${_selectedPriceRange.end.toInt()}';
      display.add(label);
    }

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: display.map((f) {
                  final isMap = f is Map;
                  final key = isMap ? f['key'] : f;
                  final name = isMap ? f['name'] : f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Chip(
                      label: Text(name),
                      backgroundColor: Colors.white,
                      onDeleted: () => _onRemoveFilter(key),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterModal,
          ),
        ],
      ),
    );
  }

  // 모든 아이템 리셋
  void _resetAllItems() {
    setState(() {
      for (final item in _items) {
        item['qty'] = 0.0;
        item['selected'] = false;
      }
    });

    for (final key in _itemKeys.values) {
      key.currentState?.resetQuantity();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasSelection = selectedItems.isNotEmpty;
    return Scaffold(
      // selectedItems 가 있을 때만 바텀 시트 표시
      bottomSheet: hasSelection ? _buildRegOrderSheet() : null,

      appBar: const MobileAppBar(
        title: Text(
          '발주 등록',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        showBasket: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            top: 10,
            left: 10,
            right: 10,
            bottom: hasSelection ? _orderSheetHeight + 10 : 10,
          ),
          child: Column(
            children: [
              _buildFilterBar(),
              const SizedBox(height: 8),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _items.isEmpty
                    ? const Center(child: Text('데이터가 없습니다.'))
                    : GridView.builder(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        itemCount: _items.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 0.68,
                            ),
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          _itemKeys[index] ??=
                              GlobalKey<ItemControlCardState>();

                          return ItemControlCard(
                            key: _itemKeys[index],
                            supplyType: item['div'] ?? '-',
                            industNm: item['partnerNm'] ?? '-',
                            itemNm: item['itemNm'] ?? '-',
                            image: item['image1'] ?? '-',
                            price: item['price'] ?? 0.0,
                            mnfct: item['mnfct'] ?? '-',
                            qty: item['qty'],
                            isSelected: item['selected'],
                            onQuantityChanged: (value) {
                              setState(() {
                                item['qty'] = value;
                                item['selected'] = value > 0;
                              });
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }
}

class FilterModal extends StatefulWidget {
  final List<String> initialCategories;
  final RangeValues initialPriceRange;
  final double priceMin;
  final double priceMax;

  const FilterModal({
    super.key,
    required this.initialCategories,
    required this.initialPriceRange,
    required this.priceMin,
    required this.priceMax,
  });

  @override
  State<FilterModal> createState() => _FilterModalState();
}

class _FilterModalState extends State<FilterModal> {
  static const Color flatGreen = Color(0xFF00B14F);
  static const _prefsKey = 'order_recent_idst_nm_searches';

  // ① 필터 칩 레이블 상수로 추출
  static const Map<String, String> _filterEstimateLabel = {
    'key': 'C',
    'name': '할인',
  };
  static const Map<String, String> _filterNormalLabel = {
    'key': 'O',
    'name': '정가',
  };

  final TextEditingController _ptnrNmCtrl = TextEditingController();
  bool _isLoading = false;

  List<String> _recentSearches = [];
  late List<String> _categories;
  late RangeValues _range;
  late List<Map<String, String>> _divs;

  @override
  void initState() {
    super.initState();
    _categories = List.from(widget.initialCategories);
    _range = widget.initialPriceRange;
    _divs = []; // 'contract', 'virtual', 'open' 중 선택된 값들

    // SharedPreferences에서 최근 검색어 로드
    SharedPreferences.getInstance().then((prefs) {
      setState(() {
        _recentSearches =
            prefs.getStringList(_prefsKey)?.toList() ?? <String>[];
      });
    });
  }

  @override
  void dispose() {
    _ptnrNmCtrl.dispose();
    super.dispose();
  }

  Future<void> _addRecentKeyword() async {
    final keyword = _ptnrNmCtrl.text.trim();

    if (keyword.isEmpty || _isLoading) return;

    // setState(() => _isLoading = true);
    _isLoading = true;

    try {
      // 이미 리스트에 있으면 추가하지 않고 종료
      if (_recentSearches.contains(keyword)) return;

      // 앞에 삽입
      _recentSearches.insert(0, keyword);

      // 최대 5개까지만 유지
      if (_recentSearches.length > 5) {
        _recentSearches = _recentSearches.sublist(0, 5);
      }

      // SharedPreferences에 저장
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_prefsKey, _recentSearches);

      setState(() {});
    } finally {
      // setState(() => _isLoading = false);
      _isLoading = false;
    }
  }

  Future<void> _removeRecentKeyword(String keyword) async {
    setState(() {
      _recentSearches.remove(keyword);
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, _recentSearches);
  }

  List<String> get _filteredRecentSearches {
    final query = _ptnrNmCtrl.text.trim().toLowerCase();
    if (query.isEmpty) return _recentSearches;
    return _recentSearches
        .where((kw) => kw.toLowerCase().contains(query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.6;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: max(300, MediaQuery.of(context).size.height * 0.4),
          maxHeight: maxHeight,
        ),
        child: Container(
          color: Colors.white,
          child: DefaultTabController(
            length: 3,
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
                        '필터',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, thickness: 1),

                // ───────── 탭바 ─────────
                const TabBar(
                  indicatorColor: flatGreen,
                  indicatorWeight: 3,
                  labelColor: flatGreen,
                  unselectedLabelColor: Colors.grey,
                  tabs: [
                    Tab(text: '업체명'),
                    Tab(text: '카테고리'),
                    Tab(text: '가격'),
                  ],
                ),
                const Divider(height: 1, thickness: 1),

                // ───────── 탭뷰 ─────────
                Expanded(
                  child: TabBarView(
                    children: [
                      // 1) 업체명
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CustomTextField(
                              controller: _ptnrNmCtrl,
                              onChanged: (_) => setState(() {}),
                              // onSubmitted: (_) async {
                              //   await _addRecentKeyword();
                              //   setState(() {
                              //     Navigator.of(context).pop({
                              //       'industNm': _idstNmCtrl.text.trim(),
                              //       'categories': categories,
                              //       'priceRange': range,
                              //       'supplyTypes': supplyTypes, // ② 클릭된 필터 타입도 반환
                              //     });
                              //     _idstNmCtrl.clear();
                              //   });
                              // },
                              onRefresh: () {
                                setState(() {
                                  _ptnrNmCtrl.clear();
                                });
                              },
                            ),
                            Expanded(
                              child: ListView.builder(
                                itemCount: _filteredRecentSearches.length,
                                itemBuilder: (context, idx) {
                                  final sKwd = _filteredRecentSearches[idx];
                                  return ListTile(
                                    onTap: () {
                                      setState(() {
                                        _ptnrNmCtrl.text = sKwd;
                                      });
                                    },
                                    title: Text(sKwd),
                                    trailing: GestureDetector(
                                      onTap: () => _removeRecentKeyword(sKwd),
                                      child: const Icon(
                                        Icons.close,
                                        color: Colors.red,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 2) 업체 구분, 카테고리 탭
                      SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // ) 계약/가상/공개 필터칩
                            const Text(
                              '업체 구분',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilterChip(
                                  label: Text(_filterEstimateLabel['name']!),
                                  selected: _divs.contains(
                                    _filterEstimateLabel,
                                  ),
                                  onSelected: (sel) => setState(() {
                                    sel
                                        ? _divs.add(_filterEstimateLabel)
                                        : _divs.remove(_filterEstimateLabel);
                                  }),
                                ),
                                FilterChip(
                                  label: Text(_filterNormalLabel['name']!),
                                  selected: _divs.contains(_filterNormalLabel),
                                  onSelected: (sel) => setState(() {
                                    sel
                                        ? _divs.add(_filterNormalLabel)
                                        : _divs.remove(_filterNormalLabel);
                                  }),
                                ),
                              ],
                            ),

                            const SizedBox(height: 24),

                            // 2) 카테고리 칩
                            const Text(
                              '카테고리',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: context
                                  .read<AppStateProvider>()
                                  .state
                                  .ctgry
                                  .mainCtgry
                                  .map((c) {
                                    final sel = _categories.contains(c);
                                    return ChoiceChip(
                                      label: Text(c),
                                      selected: sel,
                                      onSelected: (yes) => setState(() {
                                        yes
                                            ? _categories.add(c)
                                            : _categories.remove(c);
                                      }),
                                    );
                                  })
                                  .toList(),
                            ),
                          ],
                        ),
                      ),

                      // ── 3) 가격 슬라이더
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '가격: ${_range.start.toInt()}원 ~ ${_range.end.toInt()}원',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            RangeSlider(
                              values: _range,
                              min: widget.priceMin,
                              max: widget.priceMax,
                              divisions:
                                  ((widget.priceMax - widget.priceMin) ~/ 1000)
                                      .toInt(),
                              labels: RangeLabels(
                                _range.start.toInt().toString(),
                                _range.end.toInt().toString(),
                              ),
                              onChanged: (r) => setState(() => _range = r),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ───────── 적용 버튼 ─────────
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 16,
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: flatGreen,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: () async {
                      _addRecentKeyword();
                      setState(() {
                        Navigator.of(context).pop({
                          'partnerNm': _ptnrNmCtrl.text.trim(),
                          'categories': _categories,
                          'priceRange': _range,
                          'divs': _divs, // ② 클릭된 필터 타입도 반환
                        });
                        // _idstNmCtrl.clear();
                      });
                    },
                    child: const Text(
                      '적용',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
