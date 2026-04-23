import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';

class IncludedServiceFilter extends StatelessWidget {
  final VoidCallback? onContractTap;
  final VoidCallback? onInvoiceTap;

  const IncludedServiceFilter({
    super.key,
    this.onContractTap,
    this.onInvoiceTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          "${LocaleKeys.filters.tr()}:",

          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        _buildDot(AppColors.success, LocaleKeys.completed.tr(), onContractTap),
        const SizedBox(width: 12),
        _buildDot(AppColors.orange, LocaleKeys.pending.tr(), onInvoiceTap),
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
