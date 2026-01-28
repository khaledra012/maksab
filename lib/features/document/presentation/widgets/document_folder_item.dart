import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class DocumentFolderItem extends StatelessWidget {
  final FolderData folder;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onRename;
  final VoidCallback? onCreateSubfolder;
  final Widget? leading;

  const DocumentFolderItem({
    super.key,
    required this.folder,
    required this.isSelected,
    required this.onTap,
    this.onDelete,
    this.onRename,
    this.onCreateSubfolder,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? colorScheme.primary.withValues(alpha: 0.15)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
          border:
              isSelected
                  ? Border.all(color: colorScheme.primary, width: 1)
                  : null,
        ),
        child: Row(
          children: [
            if (leading != null) ...[leading!, SizedBox(width: 6.w)],

            Icon(
              Icons.folder,
              color: isSelected ? colorScheme.primary : colorScheme.secondary,
              size: 20.sp,
            ),
            SizedBox(width: 8.w),

            Expanded(
              child: Text(
                folder.folderName,
                style: TextStyles.regular14.copyWith(
                  color:
                      isSelected ? colorScheme.primary : colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),

            if (onRename != null ||
                onDelete != null ||
                onCreateSubfolder != null)
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.more_vert,
                  size: 18.sp,
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                color: colorScheme.surface,
                onSelected: (value) {
                  switch (value) {
                    case 'create_subfolder':
                      onCreateSubfolder?.call();
                      break;
                    case 'rename':
                      onRename?.call();
                      break;
                    case 'delete':
                      onDelete?.call();
                      break;
                  }
                },
                itemBuilder:
                    (context) => [
                      if (onCreateSubfolder != null)
                        PopupMenuItem(
                          value: 'create_subfolder',
                          child: Row(
                            children: [
                              Icon(
                                Icons.create_new_folder,
                                size: 18.sp,
                                color: colorScheme.onSurface,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                LocaleKeys.create_subfolder.tr(),
                                style: TextStyles.regular14,
                              ),
                            ],
                          ),
                        ),

                      if (onRename != null)
                        PopupMenuItem(
                          value: 'rename',
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit,
                                size: 18.sp,
                                color: colorScheme.onSurface,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                LocaleKeys.rename.tr(),
                                style: TextStyles.regular14,
                              ),
                            ],
                          ),
                        ),

                      if (onDelete != null)
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete,
                                color: colorScheme.error,
                                size: 18.sp,
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                LocaleKeys.delete.tr(),
                                style: TextStyles.regular14.copyWith(
                                  color: colorScheme.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
              ),
          ],
        ),
      ),
    );
  }
}
