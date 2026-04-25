import 'package:easy_localization/easy_localization.dart';
import 'package:intl/intl.dart' as intl;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/features/chat/data/models/room_messages_response.dart';
import 'package:maksab/features/chat/presentation/widgets/message_attachment_widget.dart';
import 'package:maksab/features/chat/presentation/widgets/conversation_helpers.dart';
import 'package:maksab/features/chat/presentation/widgets/voice_message_player.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';
import 'package:maksab/core/widgets/linkify_text.dart';

/// Widget for displaying received messages with improved light/dark mode colors
class ReceivedMessageWidget extends StatelessWidget {
  final MessageResult message;
  final bool isSelectionMode;
  final bool isSelected;
  final VoidCallback? onLongPress;
  final VoidCallback? onTap;
  final VoidCallback? onReply;
  final Function(Offset)? onShowContextMenu;

  const ReceivedMessageWidget({
    super.key,
    required this.message,
    this.isSelectionMode = false,
    this.isSelected = false,
    this.onLongPress,
    this.onTap,
    this.onReply,
    this.onShowContextMenu,
  });

  String formatTime(BuildContext context, DateTime? dateTime) {
    if (dateTime == null) return '';
    return DateFormat('h:mm a', context.locale.toString()).format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final avatarUrl = message.messageSender?.userAvatar ?? '';
    final senderName = message.messageSender?.userName;
    final messageText = message.messageContent;
    final hasFiles = message.messageFiles.isNotEmpty;
    final reply = message.messageReply;
    final isDeleted = message.isDeleted == true;
    // Improved colors for light/dark mode
    final messageBgColor =
        isDark
            ? const Color(0xFF2C2C2E) // Dark gray for dark mode
            : const Color(0xFFE8E8EA); // Light gray for light mode

    final messageTextColor = isDark ? Colors.white : const Color(0xFF000000);
    return GestureDetector(
      onLongPressStart: (details) {
        if (onShowContextMenu != null && !isSelectionMode) {
          onShowContextMenu!(details.globalPosition);
        }
        onLongPress?.call();
      },
      onTap: onTap,
      child: Container(
        color:
            isSelected
                ? Theme.of(context).primaryColor.withValues(alpha: 0.1)
                : null,
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (isSelectionMode)
              Padding(
                padding: const EdgeInsets.only(right: 6, bottom: 6),
                child: Icon(
                  isSelected ? Icons.check_circle : Icons.circle_outlined,
                  color:
                      isSelected ? Theme.of(context).primaryColor : Colors.grey,
                  size: 20,
                ),
              ),
            CircleAvatar(
              radius: 16,
              backgroundColor:
                  isDeleted
                      ? Colors.transparent
                      : Theme.of(context).colorScheme.secondaryContainer,
              backgroundImage:
                  !isDeleted && avatarUrl.isNotEmpty && avatarUrl != 'null'
                      ? NetworkImage(avatarUrl)
                      : null,
              child:
                  isDeleted
                      ? Icon(
                        Icons.block,
                        color: Theme.of(context).colorScheme.outline,
                        size: 16,
                      )
                      : Text(
                        senderName
                                ?.substring(
                                  0,
                                  senderName.length < 2 ? senderName.length : 2,
                                )
                                .toUpperCase() ??
                            "U",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color:
                              Theme.of(
                                context,
                              ).colorScheme.onSecondaryContainer,
                        ),
                      ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (senderName != null && senderName.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(left: 6, bottom: 2),
                      child: Text(
                        senderName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  if (isDeleted)
                    Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.7,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color:
                            Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        LocaleKeys.message_deleted.tr(),
                        style: TextStyle(
                          fontSize: 15,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (reply != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color:
                                  isDark
                                      ? Theme.of(
                                        context,
                                      ).primaryColor.withValues(alpha: 0.15)
                                      : Theme.of(
                                        context,
                                      ).primaryColor.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                              border: Border(
                                left: BorderSide(
                                  color: Theme.of(context).primaryColor,
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  reply.replySenderName ??
                                      LocaleKeys.unknown.tr(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  reply.replyContent ?? "",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color:
                                        Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.7,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: messageBgColor,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.zero,
                              topRight: Radius.circular(18),
                              bottomLeft: Radius.circular(18),
                              bottomRight: Radius.circular(18),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (hasFiles)
                                ...message.messageFiles.map((file) {
                                  final isAudio = isAudioFile(file);

                                  if (isAudio) {
                                    return VoiceMessagePlayer(
                                      audioUrl: file.filePath,
                                      isMe: false,
                                      fileId: file.fileId,
                                      fileName: file.fileName,
                                    );
                                  }
                                  return MessageAttachmentWidget(
                                    file: file,
                                    isSentByMe: false,
                                  );
                                }),
                              if (messageText != null)
                                LinkifyText(
                                  text: messageText,
                                  textDirection:
                                      intl.Bidi.detectRtlDirectionality(
                                            messageText,
                                          )
                                          ? ui.TextDirection.rtl
                                          : ui.TextDirection.ltr,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: messageTextColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  linkStyle: TextStyle(
                                    color: Theme.of(context).primaryColor,
                                    decoration: TextDecoration.underline,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (message.isPinned == true)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.push_pin,
                            size: 14,
                            color: Colors.amber.shade700,
                          ),
                        ),
                      Text(
                        formatTime(context, message.messageCreatedAt),
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget for displaying sent messages with improved light/dark mode colors
class SentMessageWidget extends StatelessWidget {
  final MessageResult message;
  final bool isSelectionMode;
  final bool isSelected;
  final VoidCallback? onLongPress;
  final VoidCallback? onTap;
  final VoidCallback? onReply;
  final Function(Offset)? onShowContextMenu;
  final VoidCallback? onDelete;

  const SentMessageWidget({
    super.key,
    required this.message,
    this.isSelectionMode = false,
    this.isSelected = false,
    this.onLongPress,
    this.onTap,
    this.onReply,
    this.onShowContextMenu,
    this.onDelete,
  });

  String formatTime(BuildContext context, DateTime? dateTime) {
    if (dateTime == null) return '';
    return DateFormat('h:mm a', context.locale.toString()).format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final messageText = message.messageContent;
    final hasFiles = message.messageFiles.isNotEmpty;
    final reply = message.messageReply;
    final senderName = message.messageSender?.userName;
    final isDeleted = message.isDeleted == true;
    final isUploading = message.isUploading;
    final uploadProgress = message.uploadProgress;

    // Improved colors for light/dark mode
    final messageBgColor =
        isDark
            ? Theme.of(context).primaryColor.withValues(alpha: 0.25)
            : Theme.of(context).primaryColor.withValues(alpha: 0.12);

    final messageTextColor = isDark ? Colors.white : const Color(0xFF000000);
    return GestureDetector(
      onLongPressStart: (details) {
        if (onShowContextMenu != null && !isSelectionMode) {
          onShowContextMenu!(details.globalPosition);
        }
        onLongPress?.call();
      },
      onTap: onTap,
      child: Container(
        color:
            isSelected
                ? Theme.of(context).primaryColor.withValues(alpha: 0.1)
                : null,
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (isDeleted)
                    Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.9,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        LocaleKeys.message_deleted.tr(),
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          fontSize: 15,
                          fontStyle: FontStyle.italic,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (reply != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color:
                                  isDark
                                      ? Theme.of(
                                        context,
                                      ).primaryColor.withValues(alpha: 0.35)
                                      : Theme.of(
                                        context,
                                      ).primaryColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border(
                                left: BorderSide(
                                  color: Theme.of(context).primaryColor,
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${LocaleKeys.you_replied_to.tr()} ${reply.replySenderName ?? LocaleKeys.unknown.tr()}",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                    color:
                                        isDark
                                            ? Colors.white
                                            : Theme.of(context).primaryColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  reply.replyContent ?? "",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color:
                                        isDark
                                            ? Colors.white70
                                            : Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.7,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: messageBgColor,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(18),
                              topRight: Radius.zero,
                              bottomLeft: Radius.circular(18),
                              bottomRight: Radius.circular(18),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (hasFiles)
                                ...message.messageFiles.map((file) {
                                  final isAudio = isAudioFile(file);

                                  return Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Opacity(
                                        opacity: isUploading ? 0.5 : 1.0,
                                        child:
                                            isAudio
                                                ? VoiceMessagePlayer(
                                                  audioUrl: file.filePath,
                                                  isMe: true,
                                                  fileId: file.fileId,
                                                  fileName: file.fileName,
                                                )
                                                : MessageAttachmentWidget(
                                                  file: file,
                                                  isSentByMe: true,
                                                ),
                                      ),
                                      if (isUploading)
                                        Positioned.fill(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.black38,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                CircularProgressIndicator(
                                                  value: uploadProgress,
                                                  color: Colors.white,
                                                  strokeWidth: 2,
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  "${(uploadProgress * 100).toInt()}%",
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                }),
                              if (messageText != null)
                                LinkifyText(
                                  text: messageText,
                                  textDirection:
                                      intl.Bidi.detectRtlDirectionality(
                                            messageText,
                                          )
                                          ? ui.TextDirection.rtl
                                          : ui.TextDirection.ltr,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    color: messageTextColor,
                                  ),
                                  linkStyle: TextStyle(
                                    color:
                                        isDark
                                            ? Colors.white
                                            : Theme.of(context).primaryColor,
                                    decoration: TextDecoration.underline,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (message.isPinned == true)
                        const Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.push_pin,
                            size: 14,
                            color: AppColors.orange,
                          ),
                        ),
                      Text(
                        formatTime(context, message.messageCreatedAt),
                        style: const TextStyle(fontSize: 11),
                      ),
                      const SizedBox(width: 4),
                      if (isUploading)
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.5,
                            color: Colors.grey,
                          ),
                        )
                      else
                        // Seen Indicator
                        GestureDetector(
                          onTap: () {
                            if (message.seenBy.isEmpty) return;

                            final isDark =
                                Theme.of(context).brightness == Brightness.dark;
                            final popupBg =
                                isDark ? const Color(0xFF1E1E1E) : Colors.white;
                            final textColor =
                                isDark ? Colors.white : Colors.black87;
                            showDialog(
                              context: context,
                              builder:
                                  (ctx) => Dialog(
                                    backgroundColor: Colors.transparent,
                                    elevation: 0,
                                    insetPadding: EdgeInsets.zero,
                                    child: Stack(
                                      children: [
                                        GestureDetector(
                                          onTap: () => appNavigator.pop(),
                                          child: Container(
                                            color: Colors.transparent,
                                          ),
                                        ),
                                        Center(
                                          child: Container(
                                            constraints: BoxConstraints(
                                              maxWidth:
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.width *
                                                  0.7,
                                              maxHeight:
                                                  MediaQuery.of(
                                                    context,
                                                  ).size.height *
                                                  0.4,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 12,
                                              horizontal: 16,
                                            ),
                                            decoration: BoxDecoration(
                                              color: popupBg,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.2),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ],
                                            ),
                                            child: SingleChildScrollView(
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children:
                                                    message.seenBy.map((seen) {
                                                      return Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                              bottom: 4,
                                                            ),
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            const Icon(
                                                              Icons
                                                                  .diamond, // Or a bullet
                                                              size: 10,
                                                              color:
                                                                  AppColors
                                                                      .orange,
                                                            ),
                                                            const SizedBox(
                                                              width: 6,
                                                            ),
                                                            Flexible(
                                                              child: RichText(
                                                                text: TextSpan(
                                                                  style: TextStyle(
                                                                    fontSize:
                                                                        12,
                                                                    color:
                                                                        textColor,
                                                                  ),
                                                                  children: [
                                                                    TextSpan(
                                                                      text:
                                                                          "${seen.displayName} : ",
                                                                      style: TextStyle(
                                                                        color:
                                                                            Theme.of(
                                                                              context,
                                                                            ).primaryColor,
                                                                        fontWeight:
                                                                            FontWeight.bold,
                                                                      ),
                                                                    ),
                                                                    TextSpan(
                                                                      text: formatTimeAgo(
                                                                        context,
                                                                        seen.seenAt,
                                                                      ),
                                                                      style: TextStyle(
                                                                        color:
                                                                            Theme.of(
                                                                              context,
                                                                            ).primaryColor,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      );
                                                    }).toList(),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(left: 2, bottom: 2),
                            child: Icon(
                              message.seenBy.isNotEmpty
                                  ? Icons.done_all
                                  : Icons.done,
                              size: 16,
                              color:
                                  message.seenBy.isNotEmpty
                                      ? Theme.of(context).primaryColor
                                      : Colors.grey,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.text,
              child: Text(
                senderName
                        ?.substring(
                          0,
                          senderName.length < 2 ? senderName.length : 2,
                        )
                        .toUpperCase() ??
                    "ME",
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (isSelectionMode)
              Padding(
                padding: const EdgeInsets.only(left: 6, bottom: 6),
                child: Icon(
                  isSelected ? Icons.check_circle : Icons.circle_outlined,
                  color:
                      isSelected ? Theme.of(context).primaryColor : Colors.grey,
                  size: 20,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
