import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/presentation/cubit/document_cubit.dart';
import 'package:tadween/features/manual_reports/presentation/widgets/breadcrumbs_widget.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class FilesHeaderWidget extends StatelessWidget {
  final FolderData? selectedFolder;
  final List<FolderData> allFolders;
  final int subfoldersCount;
  final int filesCount;

  const FilesHeaderWidget({
    super.key,
    this.selectedFolder,
    required this.allFolders,
    required this.subfoldersCount,
    required this.filesCount,
  });

  @override
  Widget build(BuildContext context) {
    final isRoot = selectedFolder == null;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).iconTheme.color!.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isRoot ? Icons.home : Icons.folder_open,
            size: 20.sp,
            color: Theme.of(context).colorScheme.primary,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selectedFolder == null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(LocaleKeys.all_files.tr(), style: TextStyles.bold16),
                    ],
                  )
                else
                  SizedBox(
                    height: 24.h,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        InkWell(
                          onTap:
                              () =>
                                  context
                                      .read<DocumentCubit>()
                                      .loadAllFolders(),
                          child: Text(
                            LocaleKeys.all_files.tr(),
                            style: TextStyles.regular14.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          size: 16.sp,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.4),
                        ),
                        BreadcrumbsWidget(
                          currentFolder: selectedFolder!,
                          allFolders: allFolders,
                        ),
                      ],
                    ),
                  ),
                if (!isRoot) SizedBox(height: 2.h),
                if (!isRoot)
                  Text(
                    '$subfoldersCount folders, $filesCount files',
                    style: TextStyles.regular12.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.refresh, size: 20.sp),
            padding: EdgeInsets.all(6.w),
            constraints: const BoxConstraints(),
            onPressed: () {
              if (selectedFolder != null) {
                context.read<DocumentCubit>().selectFolder(selectedFolder!);
              } else {
                context.read<DocumentCubit>().loadAllFolders();
              }
            },
            tooltip: LocaleKeys.refresh.tr(),
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }
}
