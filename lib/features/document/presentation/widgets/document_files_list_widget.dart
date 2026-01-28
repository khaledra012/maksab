import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/core/widgets/app_spacer.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/data/models/file_or_folder.dart';
import 'package:tadween/features/document/presentation/cubit/document_cubit.dart';
import 'package:tadween/features/document/presentation/widgets/draggable_file_item.dart';
import 'package:tadween/features/document/presentation/widgets/draggable_folder_item.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class DocumentFilesListWidget extends StatelessWidget {
  final List<FolderData> subfolders;
  final List<FileData> files;
  final List<FolderData> allFolders;
  final Function(FileData) onFileTap;
  final Function(FolderData) onShowDeleteFolderDialog;
  final Function(FolderData) onShowRenameFolderDialog;
  final Function(FolderData) onShowCreateSubfolderDialog;
  final Function(FileData) onShowRenameFileDialog;
  final Function(FileData) onShowDeleteFileDialog;

  const DocumentFilesListWidget({
    super.key,
    required this.subfolders,
    required this.files,
    required this.allFolders,
    required this.onFileTap,
    required this.onShowDeleteFolderDialog,
    required this.onShowRenameFolderDialog,
    required this.onShowCreateSubfolderDialog,
    required this.onShowRenameFileDialog,
    required this.onShowDeleteFileDialog,
  });

  @override
  Widget build(BuildContext context) {
    final allItems = [
      ...subfolders.map((f) => FileOrFolder(isFolder: true, folder: f)),
      ...files.map((f) => FileOrFolder(isFolder: false, file: f)),
    ];

    if (allItems.isEmpty) {
      return DragTarget<FileData>(
        onAcceptWithDetails: (droppedFile) {
          context.read<DocumentCubit>().moveFile(
            fileId: droppedFile.data.fileId,
            targetFolderId: 0,
          );
        },
        builder: (context, candidateData, rejectedData) {
          final isHighlighted = candidateData.isNotEmpty;
          return DragTarget<FolderData>(
            onAcceptWithDetails: (droppedFolder) {
              context.read<DocumentCubit>().moveFolder(
                folderId: droppedFolder.data.folderId.toInt(),
                targetParentId: 0,
              );
            },
            builder: (context, folderCandidateData, folderRejectedData) {
              final folderHighlighted = folderCandidateData.isNotEmpty;
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      FontAwesomeIcons.folderOpen,
                      size: 64.sp,
                      color:
                          (isHighlighted || folderHighlighted)
                              ? Theme.of(context).colorScheme.primary
                              : null,
                    ),
                    const AppSpacer(),
                    Text(
                      LocaleKeys.no_files_or_folders.tr(),
                      style: TextStyles.regular16.copyWith(
                        color:
                            (isHighlighted || folderHighlighted)
                                ? Theme.of(context).colorScheme.primary
                                : null,
                      ),
                    ),
                    if (isHighlighted || folderHighlighted)
                      Padding(
                        padding: EdgeInsets.only(top: 8.h),
                        child: Text(
                          'Drop here to move to root',
                          style: TextStyles.regular12.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      );
    }

    return DragTarget<FileData>(
      onAcceptWithDetails: (droppedFile) {
        context.read<DocumentCubit>().moveFile(
          fileId: droppedFile.data.fileId,
          targetFolderId: 0,
        );
      },
      builder: (context, candidateData, rejectedData) {
        final isHighlighted = candidateData.isNotEmpty;
        return DragTarget<FolderData>(
          onAcceptWithDetails: (droppedFolder) {
            context.read<DocumentCubit>().moveFolder(
              folderId: droppedFolder.data.folderId.toInt(),
              targetParentId: 0,
            );
          },
          builder: (context, folderCandidateData, folderRejectedData) {
            final folderHighlighted = folderCandidateData.isNotEmpty;
            return Container(
              decoration:
                  (isHighlighted || folderHighlighted)
                      ? BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.05),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8.r),
                      )
                      : null,
              child: ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                itemCount: allItems.length,
                itemBuilder: (context, index) {
                  final item = allItems[index];
                  if (item.isFolder) {
                    final isReadOnly =
                        item.folder!.folderName.toLowerCase() == 'reports';
                    return DraggableFolderItem(
                      folder: item.folder!,
                      isSelected: false,
                      onTap: () {
                        context.read<DocumentCubit>().selectFolder(
                          item.folder!,
                        );
                      },
                      onDelete:
                          isReadOnly
                              ? null
                              : () => onShowDeleteFolderDialog(item.folder!),
                      onRename:
                          isReadOnly
                              ? null
                              : () => onShowRenameFolderDialog(item.folder!),
                      onCreateSubfolder:
                          isReadOnly
                              ? null
                              : () => onShowCreateSubfolderDialog(item.folder!),
                      onDrop: (droppedFolder, targetFolder) {
                        if (droppedFolder.folderId != targetFolder.folderId) {
                          context.read<DocumentCubit>().moveFolder(
                            folderId: droppedFolder.folderId.toInt(),
                            targetParentId: targetFolder.folderId.toInt(),
                          );
                        }
                      },
                      onFileDrop: (droppedFile, targetFolder) {
                        context.read<DocumentCubit>().moveFile(
                          fileId: droppedFile.fileId,
                          targetFolderId: targetFolder.folderId.toInt(),
                        );
                      },
                      allFolders: allFolders,
                    );
                  } else {
                    return DraggableFileItem(
                      file: item.file!,
                      onTap: () => onFileTap(item.file!),
                      onEdit: () => onShowRenameFileDialog(item.file!),
                      onDelete: () => onShowDeleteFileDialog(item.file!),
                      onDrop: (targetFolder) {
                        context.read<DocumentCubit>().moveFile(
                          fileId: item.file!.fileId,
                          targetFolderId: targetFolder.folderId.toInt(),
                        );
                      },
                      allFolders: allFolders,
                    );
                  }
                },
              ),
            );
          },
        );
      },
    );
  }
}
