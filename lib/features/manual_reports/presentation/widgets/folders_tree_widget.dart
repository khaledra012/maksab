import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/presentation/cubit/document_cubit.dart';
import 'package:tadween/features/document/presentation/widgets/folder_tree_item.dart';

class FoldersTreeWidget extends StatelessWidget {
  final List<FolderData> folders;
  final FolderData? selectedFolder;

  const FoldersTreeWidget({
    super.key,
    required this.folders,
    this.selectedFolder,
  });

  List<FolderData> _buildFolderHierarchy(List<FolderData> folders) {
    final rootFolders =
        folders
            .where((f) => f.parentFolderId == null || f.parentFolderId == 0)
            .toList();

    // Fallback: If no strict roots found but we have folders, show all of them.
    // This handles cases where we filtered by name and got a specific folder that isn't a root.
    if (rootFolders.isEmpty && folders.isNotEmpty) {
      rootFolders.addAll(folders);
    }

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
          onDelete: (_) {},
          onRename: (_) {},
          onFolderDrop: (_, _) {},
          onFileDrop: (_, _) {},
          isReadOnly: (_) => true,
          onCreateSubfolder: (_) {},
        );
      },
    );
  }
}
