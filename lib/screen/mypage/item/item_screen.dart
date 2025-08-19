import 'package:aetteullo_idst/screen/mypage/item/item_dtl_screen.dart';
import 'package:aetteullo_idst/service/item_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/card/item_card.dart';
import 'package:aetteullo_idst/widget/filterbar/filter_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';

class ItemScreen extends StatefulWidget {
  const ItemScreen({super.key});

  @override
  State<ItemScreen> createState() => _ItemScreenState();
}

class _ItemScreenState extends State<ItemScreen> {
  static const double _priceRangeMinValue = 0;
  static const double _priceRangeMaxValue = 100000;

  double minPrice = _priceRangeMinValue;
  double maxPrice = _priceRangeMaxValue;
  late RangeValues _selectedPriceRange;

  final ItemService _itemService = ItemService();
  List<Map<String, dynamic>> _items = [];
  List<String> _selectedCategories = [];

  @override
  void initState() {
    super.initState();
    _selectedPriceRange = RangeValues(minPrice, maxPrice);
    _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final items = await _itemService.getItemList(
        mainCtgryList: _selectedCategories.isNotEmpty
            ? _selectedCategories
            : null,
        midCtgryList: null,
        subCtgryList: null,
        minPrice: minPrice,
        maxPrice: maxPrice,
      );
      if (!mounted) return;
      setState(() => _items = items);
    } catch (e) {
      debugPrint('ItemScreen._loadItems error: $e');
      if (!mounted) return;
      setState(() => _items = []);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('아이템을 불러오는 중에 에러가 발생했습니다.')));
    }
  }

  void _onFiltersUpdated(
    List<String> categories,
    RangeValues priceRange,
  ) async {
    setState(() {
      _selectedCategories = categories;
      _selectedPriceRange = priceRange;
      minPrice = priceRange.start;
      maxPrice = priceRange.end;
    });
    await _loadItems();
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
      setState(() => _selectedCategories.remove(label));
    }
    await _loadItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(
        title: Text(
          '품목 정보',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        showBasket: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
          child: Column(
            children: [
              FilterBar(
                selectedCategories: _selectedCategories,
                selectedPriceRange: _selectedPriceRange,
                onFilterChanged: _onFiltersUpdated,
                onRemoveFilter: _onRemoveFilter,
                priceRangeMinValue: _priceRangeMinValue,
                priceRangeMaxValue: _priceRangeMaxValue,
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _items.isEmpty
                    ? const Center(child: Text('데이터가 없습니다.'))
                    : GridView.builder(
                        itemCount: _items.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                              childAspectRatio: 0.75,
                            ),
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          return ItemCard(
                            itemNm: item['itemNm'],
                            image: item['image1'],
                            price: item['price'],
                            mnfct: item['mnfct'],
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ItemDtlScreen(
                                    itemNm: item['itemNm'],
                                    price: item['price'],
                                    unitNm: item['unitNm'] ?? '-',
                                    origin: item['origin'] ?? '-',
                                    mnfct: item['unitNm'] ?? '-',
                                    mainCtgry: item['mainCtgry'] ?? '-',
                                    midCtgry: item['midCtgry'] ?? '-',
                                    subCtgry: item['subCtgry'] ?? '-',
                                    images: [
                                      item['image1'],
                                      item['image2'],
                                      item['image3'],
                                      item['image4'],
                                      item['image5'],
                                    ],
                                  ),
                                ),
                              );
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
