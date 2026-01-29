import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/core/constant/values/colors.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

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
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: EdgeInsets.symmetric(vertical: 4.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: colorScheme.onSurface.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.filter_list_rounded,
              size: 16.sp,
              color: colorScheme.primary,
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            LocaleKeys.filters.tr(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14.sp,
              color: colorScheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
          const Spacer(),
          _buildIndicator(
            context,
            color: AppColors.success,
            label: LocaleKeys.completed.tr(),
            onTap: onContractTap,
          ),
          SizedBox(width: 8.w),
          _buildIndicator(
            context,
            color: AppColors.orange,
            label: LocaleKeys.pending.tr(),
            onTap: onInvoiceTap,
          ),
        ],
      ),
    );
  }

  Widget _buildIndicator(
    BuildContext context, {
    required Color color,
    required String label,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: color.withValues(alpha: 0.15), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8.w,
              height: 8.w,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 4),
                ],
              ),
            ),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: color.withValues(alpha: 0.9),
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
