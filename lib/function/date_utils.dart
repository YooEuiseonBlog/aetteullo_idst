import 'package:flutter/material.dart';

Future<DateTime?> pickDate({
  required BuildContext context,
  required DateTime initial,
  required String title,
}) async {
  final now = DateTime.now();
  final picked = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(now.year - 100),
    lastDate: DateTime(now.year + 100),
    helpText: title,
    cancelText: '취소',
    confirmText: '확인',
    locale: const Locale('ko'),
    useRootNavigator: true,
  );
  return picked;
}
