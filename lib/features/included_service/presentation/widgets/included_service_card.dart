import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/core/constant/values/colors.dart';
import 'package:tadween/features/included_service/data/models/contract_response.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class IncludedServiceCard extends StatelessWidget {
  final ContractResult contract;
  final bool initiallyExpanded;

  const IncludedServiceCard({
    super.key,
    required this.contract,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: colorScheme.onSurface.withValues(alpha: 0.08),
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          childrenPadding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
          leading: Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.assignment_outlined,
              color: colorScheme.primary,
              size: 20.sp,
            ),
          ),
          title: Text(
            contract.contractTaskName,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          trailing: Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: colorScheme.onSurface.withValues(alpha: 0.1),
              ),
            ),
            child: Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20.sp,
              color: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (contract.package != null) ...[
              Divider(color: colorScheme.onSurface.withValues(alpha: 0.05)),
              _buildSectionTitle(LocaleKeys.main_package.tr(), context),
              _IncludedServiceTile(
                isApproved: contract.package!.isApproved,
                name: contract.package!.packageName,
              ),
              SizedBox(height: 12.h),
            ],
            if (contract.contractSubPackage.isNotEmpty) ...[
              if (contract.package != null) SizedBox(height: 4.h),
              if (contract.package == null)
                Divider(color: colorScheme.onSurface.withValues(alpha: 0.05)),
              _buildSectionTitle(LocaleKeys.sub_services.tr(), context),
              ...contract.contractSubPackage.map(
                (s) => _IncludedServiceTile(
                  isApproved: s.isApproved,
                  name: s.subPackageName,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 12.h, bottom: 8.h),
      child: Row(
        children: [
          Container(
            width: 3.w,
            height: 14.h,
            decoration: BoxDecoration(
              color: AppColors.orange,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            title,
            style: TextStyle(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _IncludedServiceTile extends StatelessWidget {
  final bool isApproved;
  final String name;
  const _IncludedServiceTile({required this.isApproved, required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color:
            isApproved
                ? AppColors.success.withValues(alpha: 0.05)
                : AppColors.orange.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color:
              isApproved
                  ? AppColors.success.withValues(alpha: 0.15)
                  : AppColors.orange.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isApproved ? Icons.check_circle_rounded : Icons.pending_rounded,
            color: isApproved ? AppColors.success : AppColors.orange,
            size: 20.sp,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color:
                  isApproved
                      ? AppColors.success.withValues(alpha: 0.1)
                      : AppColors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              isApproved ? LocaleKeys.completed.tr() : LocaleKeys.pending.tr(),
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.bold,
                color: isApproved ? AppColors.success : AppColors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
