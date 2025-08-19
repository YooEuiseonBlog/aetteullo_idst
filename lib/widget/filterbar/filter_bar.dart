import 'package:aetteullo_idst/provider/app_state_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// 하나의 파일에서 관리하는 FilterBar + ModalContent

class FilterBar extends StatefulWidget {
  final List<String> selectedCategories;
  final RangeValues selectedPriceRange;
  final void Function(List<String> categories, RangeValues priceRange)
  onFilterChanged;
  final void Function(String) onRemoveFilter;

  /// 슬라이더 한계값: 지정하지 않으면 0~100000
  final double priceRangeMinValue;
  final double priceRangeMaxValue;

  const FilterBar({
    super.key,
    required this.selectedCategories,
    required this.selectedPriceRange,
    required this.onFilterChanged,
    required this.onRemoveFilter,
    this.priceRangeMinValue = 0,
    this.priceRangeMaxValue = 100000,
  });

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  Future<void> _openFilterModal() async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => FilterModalContent(
        initialCategories: widget.selectedCategories,
        initialPriceRange: widget.selectedPriceRange,
        priceRangeMinValue: widget.priceRangeMinValue,
        priceRangeMaxValue: widget.priceRangeMaxValue,
      ),
    );

    if (result != null) {
      widget.onFilterChanged(
        List<String>.from(result['categories'] as List),
        result['priceRange'] as RangeValues,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // 카테고리 + 가격 라벨 결합
    final displayFilters = [...widget.selectedCategories];
    if (widget.selectedPriceRange.start > widget.priceRangeMinValue ||
        widget.selectedPriceRange.end < widget.priceRangeMaxValue) {
      final label = widget.selectedPriceRange.start == widget.priceRangeMinValue
          ? '~ ${widget.selectedPriceRange.end.toInt()}'
          : widget.selectedPriceRange.end == widget.priceRangeMaxValue
          ? '${widget.selectedPriceRange.start.toInt()} ~'
          : '${widget.selectedPriceRange.start.toInt()} ~ ${widget.selectedPriceRange.end.toInt()}';
      displayFilters.add(label);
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
                children: displayFilters.map((f) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Chip(
                      backgroundColor: Colors.white,
                      label: Text(f),
                      onDeleted: () => widget.onRemoveFilter(f),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _openFilterModal,
          ),
        ],
      ),
    );
  }
}

/// Modal 내용 전용 위젯을 동일 파일에 정의
class FilterModalContent extends StatefulWidget {
  final List<String> initialCategories;
  final RangeValues initialPriceRange;
  final double priceRangeMinValue;
  final double priceRangeMaxValue;

  const FilterModalContent({
    super.key,
    required this.initialCategories,
    required this.initialPriceRange,
    required this.priceRangeMinValue,
    required this.priceRangeMaxValue,
  });

  @override
  State<FilterModalContent> createState() => _FilterModalContentState();
}

class _FilterModalContentState extends State<FilterModalContent> {
  late List<String> _categories;
  late RangeValues _priceRange;

  @override
  void initState() {
    super.initState();
    _categories = List.from(widget.initialCategories);
    _priceRange = widget.initialPriceRange;
  }

  @override
  Widget build(BuildContext context) {
    final mainCtgry = context.read<AppStateProvider>().state.ctgry.mainCtgry;

    return DefaultTabController(
      length: 2,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        padding: const EdgeInsets.all(16),
        color: Colors.white,
        child: Column(
          children: [
            const TabBar(
              indicatorColor: Colors.green,
              labelColor: Colors.green,
              unselectedLabelColor: Colors.grey,
              tabs: [
                Tab(text: '카테고리'),
                Tab(text: '가격'),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: TabBarView(
                children: [
                  // 카테고리 탭
                  SingleChildScrollView(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: mainCtgry.map((c) {
                        final sel = _categories.contains(c);
                        return ChoiceChip(
                          label: Text(c),
                          selected: sel,
                          onSelected: (yes) {
                            setState(() {
                              if (yes) {
                                _categories.add(c);
                              } else {
                                _categories.remove(c);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ),

                  // 가격 탭
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${_priceRange.start.toInt()}원 ~ ${_priceRange.end.toInt()}원',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      RangeSlider(
                        values: _priceRange,
                        min: widget.priceRangeMinValue,
                        max: widget.priceRangeMaxValue,
                        divisions:
                            ((widget.priceRangeMaxValue -
                                        widget.priceRangeMinValue) ~/
                                    1000)
                                .toInt(),
                        labels: RangeLabels(
                          _priceRange.start.toInt().toString(),
                          _priceRange.end.toInt().toString(),
                        ),
                        onChanged: (r) => setState(() => _priceRange = r),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () {
                  Navigator.pop(context, {
                    'categories': _categories,
                    'priceRange': _priceRange,
                  });
                },
                child: const Text('적용'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
