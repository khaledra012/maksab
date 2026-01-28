import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/data/models/file_or_folder.dart';
import 'package:tadween/features/document/presentation/cubit/document_cubit.dart';
import 'package:tadween/features/document/presentation/widgets/document_file_item.dart';
import 'package:tadween/features/document/presentation/widgets/document_folder_item.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class FilesListWidget extends StatelessWidget {
  final List<FolderData> subfolders;
  final List<FileData> files;
  final Function(FileData) onFileTap;

  const FilesListWidget({
    super.key,
    required this.subfolders,
    required this.files,
    required this.onFileTap,
  });

  @override
  Widget build(BuildContext context) {
    final allItems = [
      ...subfolders.map((f) => FileOrFolder(isFolder: true, folder: f)),
      ...files.map((f) => FileOrFolder(isFolder: false, file: f)),
    ];

    if (allItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.folder_open,
              size: 64.sp,
              color: Theme.of(
                context,
              ).colorScheme.outline.withValues(alpha: 0.3),
            ),
            SizedBox(height: 16.h),
            Text(
              LocaleKeys.no_files_or_folders.tr(),
              style: TextStyles.regular16.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      itemCount: allItems.length,
      itemBuilder: (context, index) {
        final item = allItems[index];

        Widget child;
        if (item.isFolder) {
          child = DocumentFolderItem(
            folder: item.folder!,
            isSelected: false,
            onTap: () {
              context.read<DocumentCubit>().selectFolder(item.folder!);
            },
            onDelete: null,
            onRename: null,
            onCreateSubfolder: null,
          );
        } else {
          child = DocumentFileItem(
            file: item.file!,
            onTap: () => onFileTap(item.file!),
            onDelete: null,
            onEdit: null,
          );
        }
        return Container(margin: EdgeInsets.only(bottom: 4.h), child: child);
      },
    );
  }
}
