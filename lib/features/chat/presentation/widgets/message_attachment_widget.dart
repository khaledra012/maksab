import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/core/enums/file_type.dart';
import 'package:maksab/features/billing/presentation/pages/pdf_screen.dart';
import 'package:maksab/features/billing/presentation/cubit/read_file/read_file_cubit.dart';
import 'package:maksab/features/chat/data/models/room_messages_response.dart';
import 'package:maksab/features/document/presentation/widgets/generic_file_viewer_dialog.dart';
import 'package:maksab/features/document/presentation/widgets/image_preview_dialog.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/features/chat/presentation/widgets/smart_file_receiver_dialog.dart';
import 'package:maksab/features/chat/presentation/widgets/conversation_helpers.dart';

/// Widget for displaying message attachments with improved styling
class MessageAttachmentWidget extends StatelessWidget {
  final MessageFile file;
  final bool isSentByMe;

  const MessageAttachmentWidget({
    super.key,
    required this.file,
    required this.isSentByMe,
  });

  @override
  Widget build(BuildContext context) {
    if (file.fileType == null) return const SizedBox.shrink();
    final ext = file.fileType!.toLowerCase();
    final isImage = ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(ext);
    final isPdf = ext == 'pdf';
    final isVideo = ['mp4', 'mov', 'avi', 'mkv'].contains(ext);
    final isAudio = isAudioFile(file);

    FileType viewerType;
    if (isImage) {
      viewerType = FileType.img;
    } else if (isPdf) {
      viewerType = FileType.pdf;
    } else if (isVideo) {
      viewerType = FileType.video;
    } else if (isAudio) {
      viewerType = FileType.audio;
    } else {
      viewerType = FileType.other;
    }

    return GestureDetector(
      onTap: () => _handleFileTap(context, viewerType),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        child:
            isImage
                ? ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _buildImage(),
                )
                : Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color:
                        isSentByMe
                            ? AppColors.greyDark.withValues(alpha: 0.15)
                            : Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          isSentByMe
                              ? AppColors.greyDark.withValues(alpha: 0.3)
                              : Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color:
                              isSentByMe
                                  ? AppColors.scaffoldBackgroundColor
                                      .withValues(alpha: 0.15)
                                  : AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(_getFileIcon(viewerType), size: 22),
                      ),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              file.originalName ??
                                  file.fileName ??
                                  LocaleKeys.attachment.tr(),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isAudio ? "VOICE" : ext.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
      ),
    );
  }

  Widget _buildImage() {
    if (file.filePath != null) {
      ImageProvider provider =
          file.filePath!.startsWith('http')
              ? NetworkImage(file.filePath!)
              : FileImage(File(file.filePath!));
      return Container(
        width: 160,
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          image: DecorationImage(image: provider, fit: BoxFit.cover),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  void _handleFileTap(BuildContext context, FileType type) {
    if (file.fileId > 0) {
      // Show smart dialog with loading/error/success states
      showDialog(
        context: context,
        builder:
            (ctx) => BlocProvider.value(
              value: context.read<ReadFileCubit>(),
              child: SmartFileReceiverDialog(file: file),
            ),
      );
      return;
    }

    if (file.filePath == null) return;
    final path = file.filePath!;
    final isNetwork = path.startsWith('http');
    final name =
        file.originalName ?? file.fileName ?? LocaleKeys.attachment.tr();

    if (type == FileType.img) {
      showDialog(
        context: context,
        builder:
            (context) => ImagePreviewDialog(fileName: name, filePath: path),
      );
    } else if (type == FileType.pdf) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder:
              (context) => PDFScreen(
                title: name,
                fileUrl: isNetwork ? path : null,
                localPath: isNetwork ? null : path,
              ),
        ),
      );
    } else {
      showDialog(
        context: context,
        builder:
            (ctx) => GenericFileViewerDialog(
              filePath: path,
              fileName: name,
              fileType: type,
            ),
      );
    }
  }

  IconData _getFileIcon(FileType type) {
    switch (type) {
      case FileType.img:
        return Icons.image_rounded;
      case FileType.pdf:
        return Icons.picture_as_pdf_rounded;
      case FileType.video:
        return Icons.videocam_rounded;
      case FileType.audio:
        return Icons.music_note_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }
}
