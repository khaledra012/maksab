import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class BillsFilterBar extends StatelessWidget {
  final VoidCallback? onContractTap;
  final VoidCallback? onInvoiceTap;

  const BillsFilterBar({super.key, this.onContractTap, this.onInvoiceTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          "${LocaleKeys.filters.tr()}:",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        Spacer(),
        _buildDot(Colors.purple, LocaleKeys.contract.tr(), onContractTap),
        const SizedBox(width: 12),
        _buildDot(Colors.green, LocaleKeys.invoice.tr(), onInvoiceTap),
        const SizedBox(width: 12),
      ],
    );
  }

  Widget _buildDot(Color color, String label, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(label),
        ],
      ),
    );
  }
}
