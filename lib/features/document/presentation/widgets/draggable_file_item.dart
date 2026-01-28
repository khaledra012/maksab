import 'package:flutter/material.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/presentation/widgets/document_file_item.dart';

class DraggableFileItem extends StatelessWidget {
  final FileData file;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final Function(FolderData) onDrop;
  final List<FolderData> allFolders;

  const DraggableFileItem({
    super.key,
    required this.file,
    this.onTap,
    this.onEdit,
    this.onDelete,
    required this.onDrop,
    required this.allFolders,
  });

  @override
  Widget build(BuildContext context) {
    return LongPressDraggable<FileData>(
      data: file,
      feedback: Material(
        color: Colors.transparent,
        elevation: 4,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.8,
          ),
          child: Opacity(
            opacity: 0.8,
            child: DocumentFileItem(
              file: file,
              onTap: onTap,
              onEdit: onEdit,
              onDelete: onDelete,
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: DocumentFileItem(
          file: file,
          onTap: onTap,
          onEdit: onEdit,
          onDelete: onDelete,
        ),
      ),
      child: DocumentFileItem(
        file: file,
        onTap: onTap,
        onEdit: onEdit,
        onDelete: onDelete,
      ),
    );
  }
}
