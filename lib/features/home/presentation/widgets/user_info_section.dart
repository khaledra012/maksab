import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/core/constant/values/text_styles.dart';
import 'package:maksab/core/widgets/app_spacer.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';

class UserInfoSection extends StatelessWidget {
  final UserInfoModel user;

  const UserInfoSection({super.key, required this.user});

  Widget _buildItem(
    FaIconData icon,
    String title,
    String value,
    BuildContext context,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: FaIcon(icon, color: colorScheme.primary, size: 18.sp),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyles.bold14.copyWith(color: AppColors.greyDark),
                ),

                const AppSpacer(heightRatio: 0.3),
                Flexible(
                  child: Text(
                    value.isNotEmpty ? value : '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyles.bold14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      _buildItem(
        FontAwesomeIcons.user,
        LocaleKeys.name.tr(),
        user.name,
        context,
      ),
      _buildItem(
        FontAwesomeIcons.envelope,
        LocaleKeys.email.tr(),
        user.email,
        context,
      ),
      _buildItem(
        FontAwesomeIcons.globe,
        LocaleKeys.country.tr(),
        user.country,
        context,
      ),
      _buildItem(
        FontAwesomeIcons.phoneVolume,
        LocaleKeys.phone_number.tr(),
        user.phone,
        context,
      ),
      if (user.businessField != null)
        _buildItem(
          FontAwesomeIcons.buildingColumns,
          LocaleKeys.business_field.tr(),
          user.businessField!,
          context,
        ),
      _buildItem(
        FontAwesomeIcons.briefcase,
        LocaleKeys.company_type.tr(),
        user.companyType,
        context,
      ),
    ];

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: 14.h),
            child: Text(
              LocaleKeys.your_information.tr(),
              style: TextStyles.bold18,
            ),
          ),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10.w,
            mainAxisSpacing: 10.h,
            childAspectRatio: 2.6,
            children: items,
          ),
        ],
      ),
    );
  }
}

class UserInfoModel {
  final String name;
  final String email;
  final String country;
  final String phone;
  final String? businessField;
  final String companyType;

  UserInfoModel({
    required this.name,
    required this.email,
    required this.country,
    required this.phone,
    this.businessField,
    required this.companyType,
  });
}
