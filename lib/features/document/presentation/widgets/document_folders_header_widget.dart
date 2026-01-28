import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class DocumentFoldersHeaderWidget extends StatelessWidget {
  final VoidCallback onUpload;
  final VoidCallback onCreateFolder;

  const DocumentFoldersHeaderWidget({
    super.key,
    required this.onUpload,
    required this.onCreateFolder,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.folder_outlined,
            size: 20.sp,
            color: Theme.of(context).colorScheme.primary,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              LocaleKeys.folders.tr(),
              style: TextStyles.bold16.copyWith(
                color: Theme.of(context).colorScheme.primary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: Icon(FontAwesomeIcons.fileArrowUp, size: 18.sp),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: onUpload,
            tooltip: LocaleKeys.upload_file.tr(),
            color: Theme.of(context).colorScheme.primary,
          ),
          SizedBox(width: 8.w),
          IconButton(
            icon: Icon(Icons.create_new_folder, size: 20.sp),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: onCreateFolder,
            tooltip: LocaleKeys.create_folder.tr(),
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}
