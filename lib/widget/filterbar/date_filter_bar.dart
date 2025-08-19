import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// 상단에 단일 날짜를 선택할 수 있는 필터 바
/// 달력 아이콘을 눌러 DatePicker를 띄우고, 선택된 날짜는 Chip으로 표시됩니다.
/// Chip의 × 버튼을 누르면 필터가 해제되어 전체 조회로 전환됩니다.
class DateFilterBar extends StatefulWidget {
  /// 초기 선택일 (nullable)
  final DateTime? initialDate;

  /// 날짜가 변경되었을 때 호출되는 콜백
  final void Function(DateTime? date) onDateChanged;

  const DateFilterBar({
    super.key,
    this.initialDate,
    required this.onDateChanged,
  });

  @override
  State<DateFilterBar> createState() => _DateFilterBarState();
}

class _DateFilterBarState extends State<DateFilterBar> {
  DateTime? _selectedDate;
  final DateFormat _formatter = DateFormat('yyyy-MM-dd');

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialDate;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 100),
      lastDate: DateTime(now.year + 100),
      helpText: '배송 요청일 선택', // 상단 안내 텍스트
      cancelText: '취소', // 취소 버튼
      confirmText: '확인', // 확인 버튼
      locale: const Locale('ko'), // 한국 로케일
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
      widget.onDateChanged(_selectedDate);
    }
  }

  void _clearDate() {
    setState(() => _selectedDate = null);
    widget.onDateChanged(null);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          // 선택된 날짜가 있으면 Chip으로 표시
          if (_selectedDate != null) ...[
            Chip(
              backgroundColor: Colors.white,
              label: Text(_formatter.format(_selectedDate!)),
              onDeleted: _clearDate,
            ),
          ],
          // Spacer를 넣어 칩(또는 빈 공간)과 버튼을 분리
          const Spacer(),
          // 달력 아이콘: 클릭 시 DatePicker 활성화
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _pickDate,
          ),
        ],
      ),
    );
  }
}
