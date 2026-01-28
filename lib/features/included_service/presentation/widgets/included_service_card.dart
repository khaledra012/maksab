import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/core/constant/values/colors.dart';
import 'package:tadween/core/constant/values/text_styles.dart';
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
      margin: EdgeInsets.symmetric(vertical: 6.h),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          hoverColor: Colors.transparent,
        ),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          tilePadding: EdgeInsets.symmetric(horizontal: 16.w),
          childrenPadding: EdgeInsets.symmetric(
            horizontal: 12.w,
            vertical: 6.h,
          ),
          title: Text(contract.contractTaskName, style: TextStyles.bold16),
          trailing: const Icon(Icons.keyboard_arrow_down_rounded, size: 24),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (contract.package != null) ...[
              _buildSectionTitle(LocaleKeys.main_package.tr()),
              _IncludedServiceTile(
                isApproved: contract.package!.isApproved,
                name: contract.package!.packageName,
              ),
              SizedBox(height: 8.h),
            ],
            if (contract.contractSubPackage.isNotEmpty) ...[
              _buildSectionTitle(LocaleKeys.sub_services.tr()),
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

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 8.w),
      child: Text(title, style: TextStyles.bold16, textAlign: TextAlign.right),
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
      margin: EdgeInsets.symmetric(vertical: 4.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color:
              isApproved
                  ? AppColors.success.withValues(alpha: 0.4)
                  : AppColors.orange.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              name,
              style: TextStyles.regular16,
              textAlign: TextAlign.right,
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            decoration: BoxDecoration(
              color:
                  isApproved
                      ? AppColors.success.withValues(alpha: 0.1)
                      : AppColors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              isApproved ? LocaleKeys.completed.tr() : LocaleKeys.pending.tr(),
              style: TextStyles.bold14.copyWith(
                color: isApproved ? AppColors.success : AppColors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
