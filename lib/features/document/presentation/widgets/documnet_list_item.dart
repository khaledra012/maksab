import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/core/constant/values/colors.dart';
import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/features/document/data/models/documnet_item.dart';

class DocumentListItem extends StatelessWidget {
  final DocumentItem item;
  final VoidCallback? onTap;

  const DocumentListItem({super.key, required this.item, this.onTap});

  IconData _getIcon() {
    switch (item.type) {
      case DocumentType.folder:
        return Icons.folder;
      case DocumentType.pdf:
        return Icons.picture_as_pdf;
      case DocumentType.image:
        return Icons.image;
      case DocumentType.doc:
        return Icons.description;
    }
  }

  Color _getColor() {
    switch (item.type) {
      case DocumentType.folder:
        return AppColors.orange;
      case DocumentType.pdf:
        return Colors.red;
      case DocumentType.image:
        return Colors.green;
      case DocumentType.doc:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: EdgeInsets.symmetric(vertical: 4.h, horizontal: 2.w),
      decoration: BoxDecoration(
        color:
            item.type == DocumentType.folder
                ? AppColors.skyBlue.withValues(alpha: 0.3)
                : colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 36.w,
          height: 36.w,
          decoration: BoxDecoration(
            color: _getColor().withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(_getIcon(), color: _getColor(), size: 25.sp),
        ),
        title: Text(
          item.name,
          style: TextStyles.bold16,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 2.h),
          child: Text(
            item.size != null ? "${item.size} • ${item.date}" : "Folder",
            style: TextStyles.regular16.copyWith(color: AppColors.greyDark),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: Icon(
          Icons.more_vert,
          color: Colors.grey.withValues(alpha: 0.5),
          size: 20.sp,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
        horizontalTitleGap: 10.w,
      ),
    );
  }
}
