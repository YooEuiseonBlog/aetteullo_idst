import 'package:aetteullo_idst/function/color_utils.dart';
import 'package:aetteullo_idst/function/format_utils.dart';
import 'package:flutter/material.dart';

class DeliCard extends StatelessWidget {
  final String invcNo;
  final String partnerNm;
  final String stat;
  final String statNm;
  final String deliDiv;
  final String deliDivNm;
  final String? deliDate;
  final double deliFee;
  final Color? statColor;
  final VoidCallback? onTap;

  const DeliCard({
    super.key,
    this.invcNo = '-',
    this.partnerNm = '-',
    this.statNm = '-',
    this.deliDivNm = '-',
    this.deliDate,
    this.deliFee = 0.0,
    this.statColor,
    this.onTap,
    this.stat = '0',
    this.deliDiv = '0',
  });

  @override
  Widget build(BuildContext context) {
    final formattedDeliFee = formatCurrency(deliFee);
    final statColor = getDeliStatColor(stat);
    final divColor = getDeliDivColor(deliDiv);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              deliDate != null && deliDate!.isNotEmpty
                  ? formatYyyyMMdd(deliDate!, '-')
                  : '-',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 4),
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
                  statNm,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: statColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('송장번호'),
                Text(
                  invcNo,
                  style: const TextStyle(
                    fontWeight: FontWeight.w400,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('배송유형'),
                Text(
                  deliDivNm,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: divColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('배송금액'),
                Text(
                  '$formattedDeliFee원',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
