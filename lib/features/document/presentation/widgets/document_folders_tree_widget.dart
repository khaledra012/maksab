import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/presentation/cubit/document_cubit.dart';
import 'package:tadween/features/document/presentation/widgets/folder_tree_item.dart';

class DocumentFoldersTreeWidget extends StatelessWidget {
  final List<FolderData> folders;
  final FolderData? selectedFolder;
  final Function(FolderData) onDelete;
  final Function(FolderData) onRename;
  final Function(FolderData, FolderData) onFolderDrop;
  final Function(FileData, FolderData) onFileDrop;
  final bool Function(FolderData) isReadOnly;
  final Function(FolderData) onCreateSubfolder;

  const DocumentFoldersTreeWidget({
    super.key,
    required this.folders,
    this.selectedFolder,
    required this.onDelete,
    required this.onRename,
    required this.onFolderDrop,
    required this.onFileDrop,
    required this.isReadOnly,
    required this.onCreateSubfolder,
  });

  List<FolderData> _buildFolderHierarchy(List<FolderData> folders) {
    final rootFolders =
        folders
            .where((f) => f.parentFolderId == null || f.parentFolderId == 0)
            .toList();
    rootFolders.sort((a, b) => a.folderName.compareTo(b.folderName));
    return rootFolders;
  }

  @override
  Widget build(BuildContext context) {
    final rootFolders = _buildFolderHierarchy(folders);
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
      itemCount: rootFolders.length,
      itemBuilder: (context, index) {
        return FolderTreeItem(
          folder: rootFolders[index],
          allFolders: folders,
          selectedFolder: selectedFolder,
          onFolderTap: (folder) {
            context.read<DocumentCubit>().selectFolder(folder);
          },
          onDelete: onDelete,
          onRename: onRename,
          onFolderDrop: onFolderDrop,
          onFileDrop: onFileDrop,
          isReadOnly: isReadOnly,
          onCreateSubfolder: onCreateSubfolder,
        );
      },
    );
  }
}
