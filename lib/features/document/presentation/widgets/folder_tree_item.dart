import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/presentation/widgets/document_folder_item.dart';

class FolderTreeItem extends StatefulWidget {
  final FolderData folder;
  final List<FolderData> allFolders;
  final FolderData? selectedFolder;
  final Function(FolderData) onFolderTap;
  final Function(FolderData) onDelete;
  final Function(FolderData) onRename;
  final Function(FolderData, FolderData)? onFolderDrop;
  final Function(FileData, FolderData)? onFileDrop;
  final bool Function(FolderData)? isReadOnly;
  final Function(FolderData)? onCreateSubfolder;

  const FolderTreeItem({
    super.key,
    required this.folder,
    required this.allFolders,
    required this.selectedFolder,
    required this.onFolderTap,
    required this.onDelete,
    required this.onRename,
    this.onFolderDrop,
    this.onFileDrop,
    this.isReadOnly,
    this.onCreateSubfolder,
  });

  @override
  State<FolderTreeItem> createState() => _FolderTreeItemState();
}

class _FolderTreeItemState extends State<FolderTreeItem> {
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    if (_shouldExpand(widget.selectedFolder)) {
      _isExpanded = true;
    }
  }

  @override
  void didUpdateWidget(FolderTreeItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedFolder != oldWidget.selectedFolder) {
      if (_shouldExpand(widget.selectedFolder)) {
        setState(() {
          _isExpanded = true;
        });
      }
    }
  }

  bool _shouldExpand(FolderData? selected) {
    if (selected == null) return false;
    if (selected.folderId == widget.folder.folderId) return true;

    var current = selected;
    while (current.parentFolderId != null && current.parentFolderId != 0) {
      if (current.parentFolderId == widget.folder.folderId) return true;
      try {
        current = widget.allFolders.firstWhere(
          (f) => f.folderId == current.parentFolderId,
        );
      } catch (e) {
        break;
      }
    }
    return false;
  }

  List<FolderData> _getChildFolders() {
    return widget.allFolders
        .where((f) => f.parentFolderId == widget.folder.folderId)
        .toList()
      ..sort((a, b) => a.folderName.compareTo(b.folderName));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final childFolders = _getChildFolders();
    final hasChildren = childFolders.isNotEmpty;
    final isSelected =
        widget.selectedFolder?.folderId == widget.folder.folderId;

    return Column(
      children: [
        DragTarget<FileData>(
          onAcceptWithDetails: (droppedFile) {
            if (widget.onFileDrop != null) {
              widget.onFileDrop!(droppedFile.data, widget.folder);
            }
          },
          builder: (context, fileCandidateData, fileRejectedData) {
            final fileHighlighted = fileCandidateData.isNotEmpty;
            return DragTarget<FolderData>(
              onAcceptWithDetails: (droppedFolder) {
                if (widget.onFolderDrop != null) {
                  widget.onFolderDrop!(droppedFolder.data, widget.folder);
                }
              },
              builder: (context, candidateData, rejectedData) {
                final isHighlighted =
                    candidateData.isNotEmpty || fileHighlighted;
                return DocumentFolderItem(
                  folder: widget.folder,
                  isSelected: isSelected || isHighlighted,
                  onTap: () {
                    if (hasChildren) {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    }
                    widget.onFolderTap(widget.folder);
                  },
                  onDelete:
                      (widget.isReadOnly?.call(widget.folder) ?? false)
                          ? null
                          : () => widget.onDelete(widget.folder),
                  onRename:
                      (widget.isReadOnly?.call(widget.folder) ?? false)
                          ? null
                          : () => widget.onRename(widget.folder),
                  onCreateSubfolder:
                      (widget.isReadOnly?.call(widget.folder) ?? false)
                          ? null
                          : (widget.onCreateSubfolder != null
                              ? () => widget.onCreateSubfolder!(widget.folder)
                              : null),
                  leading:
                      hasChildren
                          ? GestureDetector(
                            onTap: () {
                              setState(() {
                                _isExpanded = !_isExpanded;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(4.w),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Icon(
                                _isExpanded
                                    ? Icons.keyboard_arrow_down
                                    : Icons.keyboard_arrow_right,
                                size: 20.sp,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          )
                          : SizedBox(width: 24.w),
                );
              },
            );
          },
        ),
        if (_isExpanded && hasChildren)
          Padding(
            padding: EdgeInsets.only(left: 24.w),
            child: Column(
              children:
                  childFolders.map((child) {
                    return FolderTreeItem(
                      folder: child,
                      allFolders: widget.allFolders,
                      selectedFolder: widget.selectedFolder,
                      onFolderTap: widget.onFolderTap,
                      onDelete: widget.onDelete,
                      onRename: widget.onRename,
                      onFolderDrop: widget.onFolderDrop,
                      onFileDrop: widget.onFileDrop,
                      isReadOnly: widget.isReadOnly,
                      onCreateSubfolder: widget.onCreateSubfolder,
                    );
                  }).toList(),
            ),
          ),
      ],
    );
  }
}
