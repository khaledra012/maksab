import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:maksab/core/constant/values/text_styles.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';

class UploadSourceBottomSheet extends StatelessWidget {
  const UploadSourceBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: theme.colorScheme.outline.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 20.h),
          Text(LocaleKeys.select_upload_source.tr(), style: TextStyles.bold18),
          SizedBox(height: 24.h),

          // Camera Option
          _UploadSourceOption(
            icon: Icons.camera_alt_rounded,
            label: LocaleKeys.take_photo.tr(),
            onTap: () {
              Navigator.pop(context, ImageSource.camera);
            },
            theme: theme,
          ),

          SizedBox(height: 16.h),

          // Files Option
          _UploadSourceOption(
            icon: Icons.insert_drive_file_rounded,
            label: LocaleKeys.select_from_files.tr(),
            onTap: () {
              Navigator.pop(context, ImageSource.gallery);
            },
            theme: theme,
          ),

          SizedBox(height: 16.h),

          // Cancel Button
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              minimumSize: Size(double.infinity, 48.h),
            ),
            child: Text(
              LocaleKeys.cancel.tr(),
              style: TextStyles.medium16.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),

          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}

class _UploadSourceOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final ThemeData theme;

  const _UploadSourceOption({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        decoration: BoxDecoration(
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(icon, size: 24.sp, color: theme.colorScheme.primary),
            ),
            SizedBox(width: 16.w),
            Expanded(child: Text(label, style: TextStyles.medium16)),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16.sp,
              color: theme.colorScheme.outline,
            ),
          ],
        ),
      ),
    );
  }
}
