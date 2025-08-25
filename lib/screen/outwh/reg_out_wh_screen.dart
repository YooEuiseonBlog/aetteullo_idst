import 'package:aetteullo_idst/screen/outwh/modal/reg_out_wh_modal.dart';
import 'package:aetteullo_idst/screen/outwh/out_wh_success_screen.dart';
import 'package:aetteullo_idst/service/out_wh_service.dart';
import 'package:aetteullo_idst/widget/appbar/mobile_app_bar.dart';
import 'package:aetteullo_idst/widget/naviagtionbar/mobile_bottom_navigation_bar.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class RegOutWhScreen extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  const RegOutWhScreen({super.key, required this.items});

  @override
  State<RegOutWhScreen> createState() => _RegOutWhScreenState();
}

class _RegOutWhScreenState extends State<RegOutWhScreen> {
  late List<Map<String, dynamic>> _items;
  final OutWhService _outWhService = OutWhService();

  bool _isLoading = false;

  /// 하나라도 outStat == '1' 인 항목이 있으면 true
  bool get _hasCompleted => _items.any((i) => (i['outStat'] as String) == '1');

  bool get _allCompleted =>
      _items.every((i) => (i['outStat'] as String) == '1');

  List<Map<String, dynamic>> get _completedItems =>
      _items.where((i) => i['outStat'] == '1').toList();

  late Map<int, List<Map<String, dynamic>>> _stckList;

  @override
  void initState() {
    super.initState();
    _items = List<Map<String, dynamic>>.generate(widget.items.length, (idx) {
      final i = widget.items[idx];
      return {
        ...i,
        'qty': i['rmnQty'],
        'outWhList': <Map<String, dynamic>>[],
        'outStat': '0',
        'outStatNm': '선택',
        'index': idx,
      };
    });

    _selectStckList();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _selectStckList() async {
    final itemIds = widget.items.map((i) => i['itemId'] as int).toList();
    final rawList = await _outWhService.selectStckList(itemIds: itemIds);

    rawList.updateAll(
      (key, list) => list
          .map((i) => {...i, 'originalStckQty': i['stckQty'] as double? ?? 0.0})
          .toList(),
    );

    setState(() {
      _stckList = rawList;
    });
  }

  void _showBottomModalSheet({required Map<String, dynamic> item}) async {
    final outWhList = await showModalBottomSheet<List<Map<String, dynamic>>>(
      isScrollControlled: false,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      clipBehavior: Clip.antiAlias,
      context: context,
      builder: (_) =>
          RegOutWhModal(item: item, stckList: _stckList[item['itemId']] ?? []),
    );

    if (outWhList != null && outWhList.isNotEmpty) {
      setState(() {
        // 1) 아이템 상태 변경
        item['outStat'] = '1';
        item['outStatNm'] = '완료';
        item['outWhList'] = outWhList;

        // 2) _stckList 업데이트: 선택된 출고량만큼 stckQty 차감
        final list = _stckList[item['itemId']]!;
        for (final out in outWhList) {
          final stckNo = out['stckNo'] as int;
          final qty = out['qty'] as int;

          final idx = list.indexWhere((s) => s['stckNo'] == stckNo);
          if (idx != -1) {
            // 기존 stckQty에서 출고 수량만큼 차감
            list[idx]['stckQty'] = (list[idx]['stckQty'] as double) - qty;
          }
        }
      });
    }
  }

  void _submitOutWhList() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await _outWhService.submitOutWhList(items: _completedItems);
      setState(() {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OutWhSuccessScreen()),
        );
      });
    } on Exception catch (e) {
      debugPrint('_submitOutWhList error: $e');
      setState(() {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('출고 등록 중에 에러가 발생하였습니다.')));
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const MobileAppBar(title: '출고등록'),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return _buildListTile(item);
              },
            ),
          ),
        ],
      ),
      bottomSheet: _hasCompleted
          ? BottomSheet(
              onClosing: () {},
              elevation: 8, // ← 이게 그림자를 만들어 줍니다
              backgroundColor: Colors.white,
              builder: (context) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '완료된 출고: ${_items.where((i) => i['outStat'] == '1').length}건',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(
                        width: 120,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onPressed: _allCompleted ? _submitOutWhList : null,
                          child: const Text('저장'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            )
          : null,
      bottomNavigationBar: const MobileBottomNavigationBar(),
    );
  }

  ListTile _buildListTile(Map<String, dynamic> item) {
    return ListTile(
      titleAlignment: ListTileTitleAlignment.center,
      titleTextStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.green,
      ),
      leading: CachedNetworkImage(
        imageUrl: item['image1'],
        width: 48,
        height: 48,
        fit: BoxFit.cover,
      ),
      title: Text(
        '${item['itemNm']} '
        '(${(item['rmnQty'] as double).toInt()}${item['unitNm']})',
      ),
      subtitle: Row(
        children: [
          Text(
            '상태: ',
            style: TextStyle(
              color: item['outStat'] == '1' ? Colors.blue : null,
              fontWeight: item['outStat'] == '1' ? FontWeight.bold : null,
            ),
          ),
          Text(
            '${item['outStatNm']}',
            style: TextStyle(
              color: item['outStat'] == '1' ? Colors.blue : null,
              fontWeight: item['outStat'] == '1' ? FontWeight.bold : null,
            ),
          ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min, // ← 여기!
        children: [
          // ① 드롭다운
          DropdownButton<double?>(
            value:
                (item['qty'] as double?) != null && (item['qty'] as double) > 0
                ? item['qty'] as double
                : null,
            hint: const Text('선택'),
            items: [
              for (var i = 1; i <= item['rmnQty']; i++)
                DropdownMenuItem(value: i.toDouble(), child: Text('$i')),
            ],
            onChanged: (v) => setState(() {
              if (item['qty'] != v) {
                // 1) 이전에 outStat==1 이었다면, prevOut 에 저장된 출고량만큼 재고 복원
                if (item['outStat'] == '1') {
                  final prevOut =
                      (item['outWhList'] as List<Map<String, dynamic>>);
                  final list = _stckList[item['itemId']]!;
                  for (final prev in prevOut) {
                    final idx = list.indexWhere(
                      (s) => s['stckNo'] == prev['stckNo'],
                    );
                    if (idx != -1) {
                      list[idx]['stckQty'] =
                          (list[idx]['stckQty'] as double) +
                          (prev['qty'] as int);
                    }
                  }
                }

                item['qty'] = v ?? 0.0;
                item['outStat'] = '0';
                item['outStatNm'] = '선택';
                item['outWhList'] = [];
              }
            }),
          ),
          const SizedBox(width: 8),
          // ② 버튼
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: item['outStat'] == '0'
                  ? Colors.green
                  : Colors.grey,
              textStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
            onPressed: () => item['outStat'] == '0'
                ? _showBottomModalSheet(item: item)
                : null,
            child: const Text('출고'),
          ),
        ],
      ),
    );
  }
}
