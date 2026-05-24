import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:maksab/features/home/presentation/widgets/user_info_section.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';

class ModernUserProfileCard extends StatelessWidget {
  final UserInfoModel user;

  const ModernUserProfileCard({super.key, required this.user});

  Widget _buildInfoRow(
    BuildContext context,
    FaIconData icon,
    String label,
    String value,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: FaIcon(icon, color: colorScheme.primary, size: 16.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: colorScheme.onSurface.withValues(alpha: 0.5),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  value.isNotEmpty ? value : '-',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colorScheme.primary,
                      colorScheme.primary.withValues(alpha: 0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                LocaleKeys.your_information.tr(),
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          _buildInfoRow(
            context,
            FontAwesomeIcons.user,
            LocaleKeys.name.tr(),
            user.name,
          ),
          Divider(height: 1.h, color: Colors.grey.withValues(alpha: 0.1)),
          _buildInfoRow(
            context,
            FontAwesomeIcons.envelope,
            LocaleKeys.email.tr(),
            user.email,
          ),
          Divider(height: 1.h, color: Colors.grey.withValues(alpha: 0.1)),
          _buildInfoRow(
            context,
            FontAwesomeIcons.globe,
            LocaleKeys.country.tr(),
            user.country,
          ),
          Divider(height: 1.h, color: Colors.grey.withValues(alpha: 0.1)),
          _buildInfoRow(
            context,
            FontAwesomeIcons.phoneVolume,
            LocaleKeys.phone_number.tr(),
            user.phone,
          ),
          if (user.businessField != null) ...[
            Divider(height: 1.h, color: Colors.grey.withValues(alpha: 0.1)),
            _buildInfoRow(
              context,
              FontAwesomeIcons.buildingColumns,
              LocaleKeys.business_field.tr(),
              user.businessField!,
            ),
          ],
          Divider(height: 1.h, color: Colors.grey.withValues(alpha: 0.1)),
          _buildInfoRow(
            context,
            FontAwesomeIcons.briefcase,
            LocaleKeys.company_type.tr(),
            user.companyType,
          ),
        ],
      ),
    );
  }
}
