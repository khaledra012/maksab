import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tadween/core/constant/values/colors.dart';
import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/core/enums/file_type.dart';

class BillingFileTile extends StatelessWidget {
  final String fileName;
  final FileType fileType;
  final VoidCallback? onView;
  final VoidCallback? onDownload;

  const BillingFileTile({
    super.key,
    required this.fileName,
    required this.fileType,
    this.onView,
    this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: EdgeInsets.symmetric(vertical: 4.h, horizontal: 6.w),
      padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 10.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Icon(
            fileType == FileType.pdf
                ? FontAwesomeIcons.filePdf
                : FontAwesomeIcons.image,
            color: Theme.of(context).primaryColor,
            size: 22.sp,
          ),
          SizedBox(width: 10.w),
          Expanded(child: Text(fileName, style: TextStyles.regular18)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.visibility_rounded,
                  color: AppColors.skyBlue,
                  size: 22.sp,
                ),
                onPressed: onView,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.download_rounded,
                  color: Colors.grey.withValues(alpha: 0.8),
                  size: 22.sp,
                ),
                onPressed: onDownload,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
