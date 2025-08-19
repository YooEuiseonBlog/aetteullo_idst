import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:flutter/material.dart';

class SoCard extends StatelessWidget {
  final String no;
  final String partnerNm;
  final String stat1;
  final String statNm1;
  final String stat2;
  final String statNm2;
  final String? date1;
  final String? date2;
  final double amount;
  final Color? statColor;
  final VoidCallback? onTap;
  final VoidCallback? onPressFix;
  final VoidCallback? onPressReject;

  const SoCard({
    super.key,
    this.no = '-',
    this.partnerNm = '-',
    this.stat1 = '-1',
    this.statNm1 = '-',
    this.stat2 = '-1',
    this.statNm2 = '-',
    this.date1,
    this.date2,
    this.amount = 0.0,
    this.statColor,
    this.onTap,
    this.onPressFix,
    this.onPressReject,
  });

  @override
  Widget build(BuildContext context) {
    final formattedAmnt = formatCurrency(amount);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  partnerNm,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
                Text(
                  statNm1,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: statColor ?? Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('수주번호'),
                Text(
                  no,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('수주일자'),
                Text(
                  date1 != null && date1!.isNotEmpty
                      ? formatYyyyMMdd(date1!, '-')
                      : '-',
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('배송요청일자'),
                Text(
                  date2 != null && date2!.isNotEmpty
                      ? formatYyyyMMdd(date2!, '-')
                      : '-',
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('수주금액'),
                Text(
                  '$formattedAmnt원',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            if (stat1 == '0') ...[
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.green,
                        textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: onPressFix,
                      child: const Text('확정'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.red,
                        textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: onPressReject,
                      child: const Text('거절'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
