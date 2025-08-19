import 'package:aetteullo_idst/widget/button/gradient_button.dart';
import 'package:flutter/material.dart';

class RegOutWhModal extends StatefulWidget {
  final Map<String, dynamic> item;
  final List<Map<String, dynamic>> stckList;
  const RegOutWhModal({super.key, required this.item, required this.stckList});

  @override
  State<RegOutWhModal> createState() => _RegOutWhModalState();
}

class _RegOutWhModalState extends State<RegOutWhModal> {
  late Map<String, dynamic> _item;
  late List<Map<String, dynamic>> _stckList;

  /// 각 행에 stckNo, whCd, qty 를 담습니다.
  final List<Map<String, dynamic>> _outWhList = [
    {'stckNo': null, 'whCd': null, 'qty': null},
  ];

  bool get _passSave {
    final sum = _outWhList
        .where((o) => o['stckNo'] != null && o['qty'] != null)
        .fold<double>(0.0, (acc, o) => acc + (o['qty'] as num).toDouble());
    return (_item['qty'] as num).toDouble() == sum;
  }

  bool get _canAdd {
    final last = _outWhList.last;
    return !_passSave && last['stckNo'] != null && last['qty'] != null;
  }

  @override
  void initState() {
    super.initState();
    _item = {...widget.item};
    _stckList = [...widget.stckList];
  }

  void _addOutWh() {
    setState(() {
      _outWhList.add({'stckNo': null, 'whCd': null, 'qty': null});
    });
  }

  /// stckNo별로 qty 합산하고, 각 entry에 whCd도 함께 반환
  List<Map<String, dynamic>> get _groupedWhList {
    final acc = <int, int>{};
    for (final o in _outWhList) {
      final stckNo = o['stckNo'] as int?;
      final qty = (o['qty'] as num?)?.toInt() ?? 0;
      if (stckNo != null && qty > 0) {
        acc[stckNo] = (acc[stckNo] ?? 0) + qty;
      }
    }
    return acc.entries.map((e) {
      // 원본 재고 리스트에서 stckNo로 whCd 찾아오기
      final record = _stckList.firstWhere(
        (s) => s['stckNo'] == e.key,
        orElse: () => {},
      );
      return {
        'stckNo': e.key,
        'whCd': record['whCd'], // 여기서 whCd를 명시적으로 포함
        'qty': e.value,
      };
    }).toList();
  }

  void _submitOutWh() {
    Navigator.pop<List<Map<String, dynamic>>>(context, _groupedWhList);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            color: Colors.green,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '출고 창고 선택',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),

          // body
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 타이틀 + 추가 버튼
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_item['itemNm']} / ${(_item['qty'] as double).toInt()} ${_item['unitNm']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        iconSize: 30,
                        color: _canAdd ? Colors.green : Colors.grey,
                        onPressed: _canAdd ? _addOutWh : null,
                        icon: const Icon(Icons.add_box_rounded),
                      ),
                    ],
                  ),
                  const Divider(),

                  // 출고 행 목록
                  Expanded(
                    child: ListView.builder(
                      itemCount: _outWhList.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: _buildDropDownMenu(_outWhList[index], index),
                        );
                      },
                    ),
                  ),

                  // 저장 버튼
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: GradientButton(
                      mode: _passSave ? ButtonMode.success : ButtonMode.rest,
                      title: '저장',
                      onTap: _passSave ? _submitOutWh : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropDownMenu(Map<String, dynamic> outWh, int rowIndex) {
    final int totalNeeded = (_item['qty'] as num).toInt();
    final bool isLast = rowIndex == _outWhList.length - 1;
    // 취소는 첫 번째 행이 아닐 때만 허용 (rowIndex > 0)하고, 반드시 마지막 행이어야 합니다.
    final bool canCancel = isLast && rowIndex > 0;

    // (1) 이전 행에서 같은 stckNo로 이미 선택된 합계
    int usedBefore(int sno) => _outWhList
        .take(rowIndex)
        .where((o) => o['stckNo'] == sno && o['qty'] != null)
        .fold<int>(0, (sum, o) => sum + (o['qty'] as int));

    final int? stckNo = outWh['stckNo'] as int?;

    // (2) 드롭다운용 재고 옵션: originalStckQty - usedBefore
    final stockItems = _stckList.map((s) {
      final sno = s['stckNo'] as int;
      final current = (s['stckQty'] as num).toInt();
      final remaining = current - usedBefore(sno);
      return DropdownMenuItem<int?>(
        value: sno,
        child: Text('${s['whNm']} (남은: $remaining ${_item['unitNm']})'),
      );
    }).toList();

    // (3) 이 행까지 이미 채워진 수량, 남은 필요수량
    final int fulfilled = stckNo != null ? usedBefore(stckNo) : 0;
    final int remainingNeed = totalNeeded - fulfilled;

    // (4) 이 행의 남은 재고량
    final int currentStock = stckNo == null
        ? 0
        : ((_stckList.firstWhere((s) => s['stckNo'] == stckNo)['stckQty']
                      as num)
                  .toInt() -
              usedBefore(stckNo));

    // (5) 실제 선택 가능한 최대 수량 = min(currentStock, remainingNeed)
    final int maxQty = [
      currentStock,
      remainingNeed,
    ].reduce((a, b) => a < b ? a : b).clamp(0, totalNeeded);

    // (6) 수량 옵션 리스트
    final qtyItems = List.generate(
      maxQty,
      (i) => DropdownMenuItem<int?>(
        value: i + 1,
        child: Text('${i + 1} ${_item['unitNm']}'),
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // — 재고 선택 드롭다운 (마지막 행만 활성화)
          DropdownButton<int?>(
            isExpanded: true,
            hint: const Text('재고 선택'),
            value: outWh['stckNo'] as int?,
            items: stockItems,
            onChanged: isLast
                ? (newSno) => setState(() {
                    outWh['stckNo'] = newSno;
                    outWh['whCd'] = newSno == null
                        ? null
                        : _stckList.firstWhere(
                            (s) => s['stckNo'] == newSno,
                          )['whCd'];
                    outWh['qty'] = null;
                  })
                : null,
          ),

          // — 수량 선택 드롭다운 (마지막 행만 활성화)
          DropdownButton<int?>(
            isExpanded: true,
            hint: Text(stckNo == null ? '재고 먼저 선택' : '수량 선택 (최대 $maxQty)'),
            value: outWh['qty'] as int?,
            items: qtyItems,
            onChanged: isLast && maxQty > 0
                ? (newQty) => setState(() {
                    outWh['qty'] = newQty;
                  })
                : null,
          ),

          if (canCancel) ...[
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                ),
                child: const Text('취소'),
                onPressed: () => setState(() {
                  _outWhList.removeAt(rowIndex);
                }),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
