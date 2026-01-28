import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:file_picker/file_picker.dart' as file_picker;
import 'package:easy_localization/easy_localization.dart';
import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/core/enums/file_type.dart';
import 'package:tadween/core/widgets/toast.dart';
import 'package:tadween/features/document/presentation/widgets/image_preview_dialog.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/features/document/presentation/widgets/video_player_widget.dart';
import 'package:tadween/features/chat/presentation/widgets/voice_message_player.dart';
import 'package:tadween/injection_container.dart';

class GenericFileViewerDialog extends StatelessWidget {
  final String filePath;
  final String fileName;
  final FileType fileType;

  const GenericFileViewerDialog({
    super.key,
    required this.filePath,
    required this.fileName,
    required this.fileType,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
          maxWidth: MediaQuery.of(context).size.width * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12.r),
                  topRight: Radius.circular(12.r),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _getFileIcon(),
                    color: theme.colorScheme.onPrimaryContainer,
                    size: 24.sp,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      fileName,
                      style: TextStyles.bold16.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, size: 24.sp),
                    color: theme.colorScheme.onPrimaryContainer,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: Container(
                padding: EdgeInsets.all(16.w),
                child: _buildContent(context),
              ),
            ),
            // Actions
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: theme.colorScheme.outline.withValues(alpha: 0.2),
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(LocaleKeys.cancel.tr()),
                  ),
                  if (fileType != FileType.img &&
                      fileType != FileType.pdf &&
                      fileType != FileType.video &&
                      fileType != FileType.audio) ...[
                    SizedBox(width: 8.w),
                    ElevatedButton.icon(
                      onPressed: () => _downloadFile(context),
                      icon: Icon(Icons.download, size: 18.sp),
                      label: Text(LocaleKeys.download.tr()),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);
    final file = File(filePath);

    if (!file.existsSync()) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64.sp,
              color: theme.colorScheme.error,
            ),
            SizedBox(height: 16.h),
            Text(LocaleKeys.file_not_found.tr(), style: TextStyles.regular16),
          ],
        ),
      );
    }

    // Show preview for images
    if (fileType == FileType.img) {
      return Center(
        child: GestureDetector(
          onTap: () {
            showDialog(
              context: context,
              barrierColor: Colors.black,
              builder:
                  (_) => FullScreenImageViewer(
                    fileName: fileName,
                    filePath: filePath,
                  ),
            );
          },
          child: Image.file(
            file,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return _buildFileInfo(context, file);
            },
          ),
        ),
      );
    }

    // Show embedded video player
    if (fileType == FileType.video) {
      return VideoPlayerWidget(filePath: filePath);
    }

    // Show embedded audio player
    if (fileType == FileType.audio) {
      return Center(
        child: VoiceMessagePlayer(
          audioUrl: filePath,
          isMe: false, // Default to received style for viewer
        ),
      );
    }

    // For other file types (Word, Excel, etc.), show file info
    return _buildFileInfo(context, file);
  }

  Widget _buildFileInfo(BuildContext context, File file) {
    final theme = Theme.of(context);
    final fileSize = file.lengthSync();
    final sizeInMB = (fileSize / (1024 * 1024)).toStringAsFixed(2);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(_getFileIcon(), size: 80.sp, color: theme.colorScheme.primary),
          SizedBox(height: 24.h),
          Text(fileName, style: TextStyles.bold18, textAlign: TextAlign.center),
          SizedBox(height: 8.h),
          Text(
            '${fileType.toServerString().toUpperCase()} • $sizeInMB MB',
            style: TextStyles.regular14.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            LocaleKeys.preview_not_available.tr(),
            style: TextStyles.regular14.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8.h),
          Text(
            LocaleKeys.download_to_view_external.tr(),
            style: TextStyles.regular12.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  IconData _getFileIcon() {
    switch (fileType) {
      case FileType.img:
        return Icons.image;
      case FileType.pdf:
        return Icons.picture_as_pdf;
      case FileType.doc:
      case FileType.docx:
        return Icons.description;
      case FileType.xls:
      case FileType.xlsx:
        return Icons.table_chart;
      case FileType.video:
        return Icons.video_library;
      case FileType.audio:
        return Icons.audiotrack;
      case FileType.other:
        return Icons.insert_drive_file;
    }
  }

  Future<void> _downloadFile(BuildContext context) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        showErorrToast(LocaleKeys.file_not_found.tr());
        return;
      }

      // Read the file bytes first
      final bytes = await file.readAsBytes();

      // Determine file type for picker
      file_picker.FileType pickerType;
      List<String>? allowedExtensions;

      switch (fileType) {
        case FileType.img:
          pickerType = file_picker.FileType.image;
          break;
        case FileType.pdf:
          pickerType = file_picker.FileType.custom;
          allowedExtensions = ['pdf'];
          break;
        case FileType.doc:
        case FileType.docx:
          pickerType = file_picker.FileType.custom;
          allowedExtensions = ['doc', 'docx'];
          break;
        case FileType.xls:
        case FileType.xlsx:
          pickerType = file_picker.FileType.custom;
          allowedExtensions = ['xls', 'xlsx'];
          break;
        case FileType.video:
          pickerType = file_picker.FileType.video;
          break;
        case FileType.audio:
          pickerType = file_picker.FileType.audio;
          break;
        default:
          pickerType = file_picker.FileType.any;
      }

      // Show file picker to select save location
      String? outputPath = await file_picker.FilePicker.platform.saveFile(
        dialogTitle: LocaleKeys.save_file.tr(),
        fileName: fileName,
        type: pickerType,
        allowedExtensions: allowedExtensions,
        bytes: bytes,
      );

      if (outputPath == null) return; // User cancelled

      if (context.mounted) {
        showSucessToast(LocaleKeys.file_saved_successfully.tr());

        appNavigator.pop();
      }
    } catch (e, s) {
      debugPrint('Download error: $e');
      debugPrintStack(stackTrace: s);

      if (context.mounted) {
        showErorrToast(LocaleKeys.failed_to_save_file.tr());
      }
    }
  }
}
