import 'package:flutter/material.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/presentation/widgets/document_folder_item.dart';

class DraggableFolderItem extends StatelessWidget {
  final FolderData folder;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onRename;
  final VoidCallback? onCreateSubfolder;
  final Function(FolderData, FolderData)? onDrop;
  final Function(FileData, FolderData)? onFileDrop;
  final List<FolderData> allFolders;

  const DraggableFolderItem({
    super.key,
    required this.folder,
    required this.isSelected,
    required this.onTap,
    this.onDelete,
    this.onRename,
    this.onCreateSubfolder,
    this.onDrop,
    this.onFileDrop,
    required this.allFolders,
  });

  @override
  Widget build(BuildContext context) {
    return DragTarget<FileData>(
      onAcceptWithDetails: (droppedFile) {
        if (onFileDrop != null) {
          onFileDrop!(droppedFile.data, folder);
        }
      },
      builder: (context, candidateData, rejectedData) {
        final isHighlighted = candidateData.isNotEmpty;
        return DragTarget<FolderData>(
          onAcceptWithDetails: (droppedFolder) {
            if (droppedFolder.data.folderId != folder.folderId) {
              if (onDrop != null) {
                onDrop!(droppedFolder.data, folder);
              }
            }
          },
          builder: (context, folderCandidateData, folderRejectedData) {
            final folderHighlighted = folderCandidateData.isNotEmpty;
            return LongPressDraggable<FolderData>(
              data: folder,
              feedback: Material(
                color: Colors.transparent,
                elevation: 4,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.8,
                  ),
                  child: Opacity(
                    opacity: 0.8,
                    child: DocumentFolderItem(
                      folder: folder,
                      isSelected:
                          isSelected || isHighlighted || folderHighlighted,
                      onTap: onTap,
                      onDelete: onDelete,
                      onRename: onRename,
                      onCreateSubfolder: onCreateSubfolder,
                    ),
                  ),
                ),
              ),
              childWhenDragging: Opacity(
                opacity: 0.3,
                child: DocumentFolderItem(
                  folder: folder,
                  isSelected: isSelected,
                  onTap: onTap,
                  onDelete: onDelete,
                  onRename: onRename,
                  onCreateSubfolder: onCreateSubfolder,
                ),
              ),
              child: DocumentFolderItem(
                folder: folder,
                isSelected: isSelected || isHighlighted || folderHighlighted,
                onTap: onTap,
                onDelete: onDelete,
                onRename: onRename,
                onCreateSubfolder: onCreateSubfolder,
              ),
            );
          },
        );
      },
    );
  }
}
