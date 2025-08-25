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
  void _onStockSelected(Map<String, dynamic> outWh, int? newSno) {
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
        // 창고에 충분한 재고가 있으면 필요량 전체를,
        // 재고가 부족하면 재고량 전체를 할당
        final optimalQty = [
          remainingNeed,
          availableStock,
        ].reduce((a, b) => a < b ? a : b);

        // 수량 자동 설정 (최댓값으로 설정)
        if (optimalQty > 0) {
          outWh['qty'] = optimalQty;

          // 디버깅을 위한 로그 (개발 중에만 사용)
          debugPrint(
            '창고 선택: ${selectedStock['whNm']} | 재고: $availableStock | 필요량: $remainingNeed | 설정량: $optimalQty',
          );
        } else {
          outWh['qty'] = null;
        }
      } else {
        outWh['qty'] = null;
      }
    });
  }

  /// 수량 선택 시 검증 및 업데이트
  void _onQuantitySelected(Map<String, dynamic> outWh, int? newQty) {
    setState(() {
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

      if (newQty != null && newQty <= actualMax) {
        outWh['qty'] = newQty;
      } else {
        outWh['qty'] = null;
      }
    });
  }

  /// 필요량과 재고량 기반 수량 옵션 생성 (최댓값 우선 표시)
  List<DropdownMenuItem<int?>> _generateQuantityOptions(
    Map<String, dynamic> outWh,
  ) {
    final stckNo = outWh['stckNo'] as int?;
    if (stckNo == null) return [];

    final totalNeeded = (_item['qty'] as num).toInt();

    // 다른 행들의 할당된 수량 계산
    final otherAllocated = _outWhList
        .where((o) => o != outWh && o['stckNo'] != null && o['qty'] != null)
        .fold<int>(0, (sum, o) => sum + (o['qty'] as int));

    // 남은 필요량
    final remainingNeed = totalNeeded - otherAllocated;

    // 현재 창고의 사용 가능한 재고량
    final availableStock =
        _adjustedStckList.firstWhere(
              (s) => s['stckNo'] == stckNo,
              orElse: () => {'stckQty': 0},
            )['stckQty']
            as int;

    // 📌 실제 선택 가능한 최대 수량 (재고량과 필요량 중 작은 값)
    final maxSelectableQty = [
      remainingNeed,
      availableStock,
    ].reduce((a, b) => a < b ? a : b);

    if (maxSelectableQty <= 0) return [];

    // 최적 수량 (보통 최댓값과 동일)
    final optimalQty = maxSelectableQty;

    // 📌 수량 옵션 생성 (1부터 최대량까지, 최댓값을 "최대/권장"으로 표시)
    return List.generate(maxSelectableQty, (i) {
      final qty = i + 1;
      final isOptimal = qty == optimalQty;
      final isNearOptimal = qty >= (optimalQty * 0.8).round(); // 80% 이상이면 권장

      return DropdownMenuItem<int?>(
        value: qty,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$qty ${_item['unitNm']}',
              style: TextStyle(
                fontWeight: isOptimal ? FontWeight.bold : FontWeight.normal,
                color: isOptimal ? Colors.green.shade700 : Colors.black,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 최댓값 표시
                if (isOptimal) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '최대',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                // 권장 표시
                if (isNearOptimal && !isOptimal)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '권장',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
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

                  // 전체 진행 상황 요약
                  _buildProgressSummary(),
                  const SizedBox(height: 10),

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

  /// 전체 진행 상황 요약 위젯 (Flat 디자인)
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
        color: _passSave ? Colors.green.shade50 : Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _passSave ? Colors.green.shade200 : Colors.blue.shade200,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 헤더 섹션
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    _passSave ? Icons.check_circle_outline : Icons.info_outline,
                    color: _passSave
                        ? Colors.green.shade600
                        : Colors.blue.shade600,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '진행상황',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _passSave
                          ? Colors.green.shade700
                          : Colors.blue.shade700,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _passSave
                      ? Colors.green.shade100
                      : Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _passSave ? '완료' : '진행중',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _passSave
                        ? Colors.green.shade700
                        : Colors.blue.shade700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 수량 정보
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '할당량',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$totalAllocated / $totalNeeded ${_item['unitNm']}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),

          if (remaining > 0) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '남은량',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '$remaining ${_item['unitNm']}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 12),

          // 심플한 진행률 바
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progressPercentage.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: _passSave
                      ? Colors.green.shade400
                      : Colors.blue.shade400,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // 퍼센티지 표시
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${(progressPercentage * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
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
                style: TextStyle(
                  color: remaining > 0 ? Colors.black : Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: remaining > 0
                    ? Colors.green.shade100
                    : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '$remaining/$original',
                style: TextStyle(
                  fontSize: 10,
                  color: remaining > 0 ? Colors.green.shade700 : Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();

    // 수량 옵션 생성 (개선된 버전)
    final qtyItems = _generateQuantityOptions(outWh);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isLast ? Colors.green.shade300 : Colors.grey.shade300,
          width: isLast ? 2 : 1,
        ),
        color: isLast ? Colors.green.shade50 : Colors.grey.shade50,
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
                  color: isLast ? Colors.green : Colors.grey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    '${rowIndex + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isLast ? '새 출고 설정' : '출고 ${rowIndex + 1}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isLast ? Colors.green.shade700 : Colors.grey.shade700,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 재고 선택 드롭다운
          DropdownButton<int?>(
            isExpanded: true,
            hint: const Text('창고 선택'),
            value: outWh['stckNo'] as int?,
            items: stockItems,
            onChanged: isLast
                ? (newSno) => _onStockSelected(outWh, newSno)
                : null,
          ),

          const SizedBox(height: 8),

          // 수량 선택 드롭다운
          DropdownButton<int?>(
            isExpanded: true,
            hint: Text(
              stckNo == null
                  ? '창고를 먼저 선택하세요'
                  : qtyItems.isEmpty
                  ? '선택 가능한 수량이 없습니다'
                  : '수량 선택 (자동 설정됨)',
              style: TextStyle(
                color: stckNo != null && outWh['qty'] != null
                    ? Colors.green.shade600
                    : Colors.grey.shade600,
                fontWeight: stckNo != null && outWh['qty'] != null
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
            ),
            value: outWh['qty'] as int?,
            items: qtyItems,
            onChanged: isLast && qtyItems.isNotEmpty
                ? (newQty) => _onQuantitySelected(outWh, newQty)
                : null,
          ),

          // 현재 행 정보 표시
          if (stckNo != null) ...[
            const SizedBox(height: 12),
            _buildRowInfo(outWh),
          ],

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
                child: const Text('이 행 삭제'),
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

  /// 행별 상세 정보 표시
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
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warehouse, size: 16, color: Colors.blue.shade600),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  whNm,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.inventory, size: 16, color: Colors.green.shade600),
              const SizedBox(width: 6),
              Text(
                '사용 가능 재고: $availableQty ${_item['unitNm']}',
                style: TextStyle(fontSize: 12, color: Colors.green.shade600),
              ),
            ],
          ),
          if (qty != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.output, size: 16, color: Colors.orange.shade600),
                const SizedBox(width: 6),
                Text(
                  '출고 예정: $qty ${_item['unitNm']}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange.shade600,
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
