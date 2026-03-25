import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:maksab/features/chat/data/models/room_messages_response.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';

bool isAudioFile(MessageFile file) {
  final type = file.fileType?.toLowerCase() ?? '';
  final path = file.filePath?.toLowerCase() ?? '';
  final name = (file.fileName ?? file.originalName ?? '').toLowerCase();

  return type.contains('audio') ||
      type.contains('m4a') ||
      type.contains('mp3') ||
      type.contains('wav') ||
      type.contains('aac') ||
      type.contains('opus') ||
      type.contains('ogg') ||
      type.contains('amr') ||
      type.contains('caf') ||
      type.contains('weba') ||
      path.contains('.m4a') ||
      path.contains('.mp3') ||
      path.contains('.wav') ||
      path.contains('.aac') ||
      path.contains('.opus') ||
      path.contains('.ogg') ||
      path.contains('.amr') ||
      path.contains('.caf') ||
      path.contains('.weba') ||
      name.contains('.m4a') ||
      name.contains('.mp3') ||
      name.contains('.wav') ||
      name.contains('.aac') ||
      name.contains('.opus') ||
      name.contains('.ogg') ||
      name.contains('.amr') ||
      name.contains('.caf') ||
      name.contains('.weba') ||
      name.startsWith('voice_');
}

/// Premium date divider widget for conversation screen
class PremiumDateDivider extends StatelessWidget {
  final String date;
  const PremiumDateDivider({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            date,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}

/// Premium reply preview widget with improved colors
class PremiumReplyPreview extends StatelessWidget {
  final VoidCallback onClear;
  final String? senderName;
  final String? content;

  const PremiumReplyPreview({
    super.key,
    required this.onClear,
    required this.senderName,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:
            isDark
                ? const Color(0xFF2C2C2E)
                : Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isDark
                  ? Theme.of(context).primaryColor.withValues(alpha: 0.3)
                  : Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 36,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${LocaleKeys.replying_to.tr()} ${senderName ?? LocaleKeys.unknown.tr()}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  content ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: onClear,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            splashRadius: 20,
          ),
        ],
      ),
    );
  }
}

/// Premium file chip widget with improved colors
class PremiumFileChip extends StatelessWidget {
  final String path;
  final VoidCallback onRemove;

  const PremiumFileChip({
    super.key,
    required this.path,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filename = path.split('/').last;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: Stack(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color:
                  isDark
                      ? const Color(0xFF2C2C2E)
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.insert_drive_file,
                  size: 24,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
                const SizedBox(height: 4),
                Text(
                  filename.length > 8
                      ? '${filename.substring(0, 6)}..'
                      : filename,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          Positioned(
            top: -6,
            right: -6,
            child: Material(
              type: MaterialType.circle,
              color: Theme.of(context).primaryColor,
              child: IconButton(
                icon: const Icon(Icons.close, size: 14, color: Colors.white),
                onPressed: onRemove,
                padding: EdgeInsets.zero,
                splashRadius: 14,
                constraints: const BoxConstraints(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Date divider widget for conversation screen
class DateDivider extends StatelessWidget {
  final String date;
  const DateDivider({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          date,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

String formatTimeAgo(BuildContext context, DateTime? date) {
  if (date == null) return '';
  final now = DateTime.now();
  final difference = now.difference(date);

  if (difference.inDays > 365) {
    return '${(difference.inDays / 365).floor()} ${LocaleKeys.durationUnits_year.tr()}';
  } else if (difference.inDays > 30) {
    return '${(difference.inDays / 30).floor()} ${LocaleKeys.durationUnits_month.tr()}';
  } else if (difference.inDays > 0) {
    return '${difference.inDays}${LocaleKeys.d_ago.tr()}';
  } else if (difference.inHours > 0) {
    return '${difference.inHours}${LocaleKeys.h_ago.tr()}';
  } else if (difference.inMinutes > 0) {
    return '${difference.inMinutes}${LocaleKeys.m_ago.tr()}';
  } else {
    return LocaleKeys.just_now.tr();
  }
}
