import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:tadween/core/widgets/spinner_loading.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/presentation/cubit/document_cubit.dart';
import 'package:tadween/features/document/presentation/widgets/document_folders_header_widget.dart';
import 'package:tadween/features/document/presentation/widgets/document_folders_tree_widget.dart';

class DocumentDrawer extends StatelessWidget {
  final VoidCallback onUpload;
  final VoidCallback onCreateFolder;
  final Function(FolderData) onDeleteFolder;
  final Function(FolderData) onRenameFolder;
  final Function(FolderData, FolderData) onFolderDrop;
  final Function(FileData, FolderData) onFileDrop;
  final bool Function(FolderData) isReadOnly;
  final Function(FolderData) onCreateSubfolder;

  const DocumentDrawer({
    super.key,
    required this.onUpload,
    required this.onCreateFolder,
    required this.onDeleteFolder,
    required this.onRenameFolder,
    required this.onFolderDrop,
    required this.onFileDrop,
    required this.isReadOnly,
    required this.onCreateSubfolder,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 300.w,
      child: BlocBuilder<DocumentCubit, DocumentState>(
        builder: (context, state) {
          return Column(
            children: [
              SizedBox(height: MediaQuery.of(context).padding.top + 16.h),
              DocumentFoldersHeaderWidget(
                onUpload: onUpload,
                onCreateFolder: onCreateFolder,
              ),
              if (state is DocumentFoldersLoaded)
                Expanded(
                  child: DocumentFoldersTreeWidget(
                    folders: state.folders,
                    selectedFolder: state.selectedFolder,
                    onDelete: onDeleteFolder,
                    onRename: onRenameFolder,
                    onFolderDrop: onFolderDrop,
                    onFileDrop: onFileDrop,
                    isReadOnly: isReadOnly,
                    onCreateSubfolder: onCreateSubfolder,
                  ),
                )
              else
                const Expanded(child: Center(child: SpinnerLoading())),
            ],
          );
        },
      ),
    );
  }
}
