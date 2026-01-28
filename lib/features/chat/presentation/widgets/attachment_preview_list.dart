import 'dart:io';
import 'package:flutter/material.dart';
import 'package:tadween/core/constant/values/colors.dart';

/// Widget that displays selected file attachments with preview and remove option
class AttachmentPreviewList extends StatelessWidget {
  final List<String> filePaths;
  final Function(int) onRemoveFile;

  const AttachmentPreviewList({
    super.key,
    required this.filePaths,
    required this.onRemoveFile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: filePaths.length,
        itemBuilder: (context, index) {
          final filePath = filePaths[index];
          final fileName = filePath.split('/').last.split('\\').last;
          final isImage = _isImageFile(fileName);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _FilePreviewCard(
              filePath: filePath,
              fileName: fileName,
              isImage: isImage,
              onRemove: () => onRemoveFile(index),
            ),
          );
        },
      ),
    );
  }

  bool _isImageFile(String fileName) {
    final extension = fileName.toLowerCase().split('.').last;
    return ['jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp'].contains(extension);
  }
}

/// Individual file preview card
class _FilePreviewCard extends StatelessWidget {
  final String filePath;
  final String fileName;
  final bool isImage;
  final VoidCallback onRemove;

  const _FilePreviewCard({
    required this.filePath,
    required this.fileName,
    required this.isImage,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 80,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2C2E) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // File preview (image or icon)
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  child:
                      isImage
                          ? Image.file(
                            File(filePath),
                            width: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return _buildFileIcon();
                            },
                          )
                          : _buildFileIcon(),
                ),
              ),
              // File name
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color:
                      isDark ? const Color(0xFF1C1C1E) : Colors.grey.shade200,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(12),
                  ),
                ),
                child: Text(
                  fileName.length > 10
                      ? '${fileName.substring(0, 7)}...'
                      : fileName,
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          // Close button
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.orange,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 4,
                    ),
                  ],
                ),
                child: const Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileIcon() {
    final extension = fileName.toLowerCase().split('.').last;
    IconData icon;
    Color color;

    switch (extension) {
      case 'pdf':
        icon = Icons.picture_as_pdf;
        color = Colors.red;
        break;
      case 'doc':
      case 'docx':
        icon = Icons.description;
        color = Colors.blue;
        break;
      case 'xls':
      case 'xlsx':
        icon = Icons.table_chart;
        color = Colors.green;
        break;
      case 'txt':
        icon = Icons.text_snippet;
        color = Colors.grey;
        break;
      default:
        icon = Icons.insert_drive_file;
        color = Colors.orange;
    }

    return Center(child: Icon(icon, size: 40, color: color));
  }
}
