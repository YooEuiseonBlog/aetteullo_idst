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

  // 수량 입력을 위한 TextEditingController들
  final List<TextEditingController> _qtyControllers = [TextEditingController()];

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

  @override
  void dispose() {
    for (final controller in _qtyControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addOutWh() {
    setState(() {
      _outWhList.add({'stckNo': null, 'whCd': null, 'qty': null});
      _qtyControllers.add(TextEditingController());
    });
  }

  /// 이미 사용된 재고량을 실시간으로 차감하여 표시할 재고 리스트를 반환
  List<Map<String, dynamic>> get _adjustedStckList {
    final adjustedList = <Map<String, dynamic>>[];

    for (final stock in _stckList) {
      final stckNo = stock['stckNo'] as int;
      final originalQty = (stock['stckQty'] as num).toInt();

      // 현재 _outWhList에서 이 재고번호로 이미 할당된 수량 계산
      final usedQty = _outWhList
          .where((o) => o['stckNo'] == stckNo && o['qty'] != null)
          .fold<int>(0, (sum, o) => sum + (o['qty'] as int));

      final remainingQty = originalQty - usedQty;

      // 남은 수량이 있는 재고만 표시
      if (remainingQty > 0) {
        adjustedList.add({
          ...stock,
          'stckQty': remainingQty, // 차감된 수량으로 업데이트
          'originalQty': originalQty, // 원본 수량도 보관
        });
      }
    }

    return adjustedList;
  }

  /// 창고 선택 시 최적 수량 자동 설정 (재고량과 필요량 고려)
  void _onStockSelected(Map<String, dynamic> outWh, int? newSno, int index) {
    setState(() {
      outWh['stckNo'] = newSno;
      outWh['whCd'] = newSno == null
          ? null
          : _stckList.firstWhere((s) => s['stckNo'] == newSno)['whCd'];

      if (newSno != null) {
        // 전체 필요량
        final totalNeeded = (_item['qty'] as num).toInt();

        // 이미 할당된 수량 (현재 행 제외)
        final alreadyFulfilled = _outWhList
            .where((o) => o != outWh && o['stckNo'] != null && o['qty'] != null)
            .fold<int>(0, (sum, o) => sum + (o['qty'] as int));

        // 남은 필요량
        final remainingNeed = totalNeeded - alreadyFulfilled;

        // 선택된 창고의 현재 사용 가능한 재고량
        final selectedStock = _adjustedStckList.firstWhere(
          (s) => s['stckNo'] == newSno,
          orElse: () => {'stckQty': 0},
        );
        final availableStock = (selectedStock['stckQty'] as num).toInt();

        // 📌 최적 수량 계산: min(남은 필요량, 창고 재고량)
        final optimalQty = [
          remainingNeed,
          availableStock,
        ].reduce((a, b) => a < b ? a : b);

        // 수량 자동 설정
        if (optimalQty > 0) {
          outWh['qty'] = optimalQty;
          _qtyControllers[index].text = optimalQty.toString();
        } else {
          outWh['qty'] = null;
          _qtyControllers[index].clear();
        }
      } else {
        outWh['qty'] = null;
        _qtyControllers[index].clear();
      }
    });
  }

  /// 수량 입력 시 검증 및 업데이트
  void _onQuantityChanged(Map<String, dynamic> outWh, String value, int index) {
    final inputQty = int.tryParse(value);

    if (inputQty == null || inputQty <= 0) {
      setState(() {
        outWh['qty'] = null;
      });
      return;
    }

    final totalNeeded = (_item['qty'] as num).toInt();

    // 다른 행들의 할당된 수량
    final otherAllocated = _outWhList
        .where((o) => o != outWh && o['stckNo'] != null && o['qty'] != null)
        .fold<int>(0, (sum, o) => sum + (o['qty'] as int));

    // 현재 선택 가능한 최대량
    final maxAllowable = totalNeeded - otherAllocated;

    // 선택된 창고의 재고량
    final stckNo = outWh['stckNo'] as int?;
    final availableStock = stckNo == null
        ? 0
        : _adjustedStckList.firstWhere(
                (s) => s['stckNo'] == stckNo,
                orElse: () => {'stckQty': 0},
              )['stckQty']
              as int;

    // 실제 설정 가능한 수량 (재고량과 필요량 중 작은 값)
    final actualMax = [
      maxAllowable,
      availableStock,
    ].reduce((a, b) => a < b ? a : b);

    setState(() {
      if (inputQty <= actualMax) {
        outWh['qty'] = inputQty;
      } else {
        // 창고량보다 오버 시 창고 최댓값으로 변경
        outWh['qty'] = actualMax;
        _qtyControllers[index].text = actualMax.toString();
        _qtyControllers[index].selection = TextSelection.fromPosition(
          TextPosition(offset: actualMax.toString().length),
        );
      }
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            color: Colors.grey.shade800,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '출고 창고 선택',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Colors.white, size: 24),
                ),
              ],
            ),
          ),

          // body
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 타이틀 + 추가 버튼
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '${_item['itemNm']} / ${(_item['qty'] as double).toInt()} ${_item['unitNm']}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      Material(
                        color: _canAdd
                            ? Colors.blue.shade600
                            : Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: _canAdd ? _addOutWh : null,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 전체 진행 상황 요약
                  _buildProgressSummary(),
                  const SizedBox(height: 16),

                  // 출고 행 목록
                  Expanded(
                    child: ListView.builder(
                      itemCount: _outWhList.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildDropDownMenu(_outWhList[index], index),
                        );
                      },
                    ),
                  ),

                  // 저장 버튼
                  SizedBox(
                    width: double.infinity,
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

  /// 전체 진행 상황 요약 위젯 (더 플랫한 디자인)
  Widget _buildProgressSummary() {
    final totalNeeded = (_item['qty'] as num).toInt();
    final totalAllocated = _outWhList
        .where((o) => o['stckNo'] != null && o['qty'] != null)
        .fold<int>(0, (sum, o) => sum + (o['qty'] as int));
    final remaining = totalNeeded - totalAllocated;

    final progressPercentage = totalAllocated / totalNeeded;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          // 수량 정보
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '할당량',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
              ),
              Text(
                '$totalAllocated / $totalNeeded ${_item['unitNm']}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),

          if (remaining > 0) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '남은량',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                ),
                Text(
                  '$remaining ${_item['unitNm']}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 12),

          // 심플한 진행률 바 (항상 표시)
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progressPercentage.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: _passSave ? Colors.green : Colors.green,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // 상태와 퍼센티지 (항상 표시)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _passSave ? Colors.green : Colors.green,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _passSave ? '완료' : '진행중',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                '${(progressPercentage * 100).toStringAsFixed(0)}%',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDropDownMenu(Map<String, dynamic> outWh, int rowIndex) {
    final bool isLast = rowIndex == _outWhList.length - 1;
    final bool canCancel = isLast && rowIndex > 0;
    final int? stckNo = outWh['stckNo'] as int?;

    // 실시간으로 차감된 재고 리스트 사용
    final adjustedStocks = _adjustedStckList;

    // 드롭다운용 재고 옵션
    final stockItems = adjustedStocks.map((s) {
      final sno = s['stckNo'] as int;
      final remaining = (s['stckQty'] as num).toInt();
      final original = (s['originalQty'] as num).toInt();

      return DropdownMenuItem<int?>(
        value: sno,
        child: Row(
          children: [
            Expanded(
              child: Text(
                '${s['whNm']}',
                style: const TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '$remaining/$original',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300, width: 1),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 행 제목
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.grey.shade600,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Center(
                  child: Text(
                    '${rowIndex + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '출고 ${rowIndex + 1}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 재고 선택 드롭다운
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(4),
            ),
            child: DropdownButton<int?>(
              isExpanded: true,
              underline: const SizedBox(),
              hint: const Text('창고 선택'),
              value: outWh['stckNo'] as int?,
              items: stockItems,
              onChanged: (newSno) => _onStockSelected(outWh, newSno, rowIndex),
            ),
          ),

          const SizedBox(height: 12),

          // 수량 입력 필드
          TextFormField(
            controller: _qtyControllers[rowIndex],
            enabled: stckNo != null,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: '수량',
              hintText: stckNo == null ? '창고를 먼저 선택하세요' : '수량 입력',
              suffixText: _item['unitNm'],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: const BorderSide(color: Colors.green, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 16,
              ),
            ),
            onChanged: (value) => _onQuantityChanged(outWh, value, rowIndex),
          ),

          // 현재 행 정보 표시
          if (stckNo != null) ...[
            const SizedBox(height: 12),
            _buildRowInfo(outWh),
          ],

          if (canCancel) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: const Text('이 행 삭제'),
                onPressed: () => setState(() {
                  _outWhList.removeAt(rowIndex);
                  _qtyControllers[rowIndex].dispose();
                  _qtyControllers.removeAt(rowIndex);
                }),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 행별 상세 정보 표시 (플랫 디자인)
  Widget _buildRowInfo(Map<String, dynamic> outWh) {
    final stckNo = outWh['stckNo'] as int;
    final qty = outWh['qty'] as int?;

    final selectedStock = _adjustedStckList.firstWhere(
      (s) => s['stckNo'] == stckNo,
      orElse: () => {'stckQty': 0, 'whNm': '알 수 없음'},
    );

    final availableQty = (selectedStock['stckQty'] as num).toInt();
    final whNm = selectedStock['whNm'] as String;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warehouse, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  whNm,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.inventory, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 6),
              Text(
                '사용 가능: $availableQty ${_item['unitNm']}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
            ],
          ),
          if (qty != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.output, size: 16, color: Colors.grey.shade600),
                const SizedBox(width: 6),
                Text(
                  '출고 예정: $qty ${_item['unitNm']}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
