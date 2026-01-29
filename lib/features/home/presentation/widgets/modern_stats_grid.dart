import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class ModernStatsGrid extends StatelessWidget {
  final int joinedChats;
  final bool isSubscriptionActive;

  const ModernStatsGrid({
    super.key,
    required this.joinedChats,
    required this.isSubscriptionActive,
  });

  Widget _buildStatCard({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
    required Color backgroundColor,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: iconColor, size: 24.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              color: colorScheme.onSurface.withValues(alpha: 0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 1.3,
      children: [
        _buildStatCard(
          context: context,
          icon: Icons.chat_bubble_rounded,
          label: LocaleKeys.joined_chats.tr(),
          value: '$joinedChats',
          iconColor: const Color(0xFF6366F1),
          backgroundColor: const Color(0xFF6366F1).withValues(alpha: 0.1),
        ),
        _buildStatCard(
          context: context,
          icon:
              isSubscriptionActive
                  ? Icons.check_circle_rounded
                  : Icons.cancel_rounded,
          label: LocaleKeys.subscription.tr(),
          value:
              isSubscriptionActive
                  ? LocaleKeys.subscription_active.tr()
                  : LocaleKeys.subscription_inactive.tr(),
          iconColor:
              isSubscriptionActive
                  ? const Color(0xFF10B981)
                  : const Color(0xFFEF4444),
          backgroundColor:
              isSubscriptionActive
                  ? const Color(0xFF10B981).withValues(alpha: 0.1)
                  : const Color(0xFFEF4444).withValues(alpha: 0.1),
        ),
      ],
    );
  }
}
