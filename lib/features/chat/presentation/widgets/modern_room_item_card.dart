import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tadween/features/chat/data/models/all_rooms_response.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class ModernRoomItemCard extends StatelessWidget {
  final Result room;
  final VoidCallback? onTap;
  final VoidCallback? onPinToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ModernRoomItemCard({
    super.key,
    required this.room,
    this.onTap,
    this.onPinToggle,
    this.onEdit,
    this.onDelete,
  });

  String _formatTimeAgo(DateTime? dateTime) {
    if (dateTime == null) return '';

    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return LocaleKeys.just_now.tr();
        }
        return LocaleKeys.m_ago.tr(args: [difference.inMinutes.toString()]);
      }
      return LocaleKeys.h_ago.tr(args: [difference.inHours.toString()]);
    } else if (difference.inDays == 1) {
      return LocaleKeys.yesterday.tr();
    } else if (difference.inDays < 7) {
      return LocaleKeys.d_ago.tr(args: [difference.inDays.toString()]);
    } else {
      return DateFormat('MMM d').format(dateTime);
    }
  }

  String _getLastMessageText() {
    if (room.lastMessage == null) return LocaleKeys.no_messages_yet.tr();

    final hasFiles = room.lastMessage!.messageFiles?.isNotEmpty ?? false;
    final hasText = room.lastMessage!.messageContent?.isNotEmpty ?? false;

    if (hasFiles && hasText) {
      return '${room.lastMessage!.messageContent}';
    } else if (hasFiles) {
      return LocaleKeys.attachment.tr();
    } else {
      return room.lastMessage!.messageContent ??
          LocaleKeys.no_messages_yet.tr();
    }
  }

  String _formatRoomMembers() {
    final members = <String>[];
    for (var user in room.roomUsers) {
      if (user.userName != null) members.add(user.userName!);
    }
    for (var customer in room.roomCustomers) {
      members.add(customer.customerName);
    }

    if (members.isEmpty) return '';
    if (members.length <= 2) return members.join(', ');
    return '${members.take(2).join(', ')} +${members.length - 2}';
  }

  @override
  Widget build(BuildContext context) {
    final lastMessageTime = room.lastMessage?.messageCreatedAt;
    final timeAgo = _formatTimeAgo(lastMessageTime);
    final lastMessageContent = _getLastMessageText();
    final isPinned = room.roomIsFavorite ?? false;
    final colorScheme = Theme.of(context).colorScheme;
    final isPrivate = room.roomType?.toLowerCase() == 'private';
    final hasUnread = room.unreadCount != null && room.unreadCount! > 0;
    final members = _formatRoomMembers();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: colorScheme.onSurface.withValues(alpha: 0.1)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20.r),
          child: Padding(
            padding: EdgeInsets.all(12.w),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  // --- Avatar Section ---
                  _buildAvatar(isPrivate, isPinned),

                  SizedBox(width: 14.w),

                  // --- Content Section ---
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                room.roomName,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                  letterSpacing: -0.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4.h),

                        // Message / Typing Row
                        Row(
                          children: [
                            Expanded(
                              child: _buildMessageRow(
                                context,
                                lastMessageContent,
                              ),
                            ),
                            if (timeAgo.isNotEmpty)
                              Text(
                                timeAgo,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color:
                                      hasUnread
                                          ? colorScheme.primary
                                          : colorScheme.onSurface.withValues(
                                            alpha: 0.4,
                                          ),
                                  fontWeight:
                                      hasUnread
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                ),
                              ),
                          ],
                        ),

                        if (members.isNotEmpty) ...[
                          SizedBox(height: 4.h),
                          Text(
                            members,
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.35,
                              ),
                              fontWeight: FontWeight.w400,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),

                  SizedBox(width: 8.w),

                  // --- Actions Section ---
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (onEdit != null || onDelete != null)
                        _buildOptionsMenu(context),

                      const Spacer(),

                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (hasUnread) _buildUnreadBadge(colorScheme),
                          if (onPinToggle != null) ...[
                            SizedBox(width: 8.w),
                            _buildPinButton(isPinned, colorScheme),
                          ],
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(bool isPrivate, bool isPinned) {
    return Stack(
      children: [
        Container(
          width: 58.w,
          height: 58.w,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors:
                  isPrivate
                      ? [const Color(0xFF6366F1), const Color(0xFF4338CA)]
                      : [const Color(0xFFA855F7), const Color(0xFF7E22CE)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18.r),
            boxShadow: [
              BoxShadow(
                color: (isPrivate
                        ? const Color(0xFF6366F1)
                        : const Color(0xFFA855F7))
                    .withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Icon(
              isPrivate ? FontAwesomeIcons.user : FontAwesomeIcons.users,
              color: Colors.white,
              size: 24.sp,
            ),
          ),
        ),
        if (isPinned)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Icon(
                Icons.star_rounded,
                size: 12.sp,
                color: Colors.amber.shade600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMessageRow(BuildContext context, String content) {
    final colorScheme = Theme.of(context).colorScheme;
    final isTyping = room.typingUsers != null && room.typingUsers!.isNotEmpty;
    final hasUnread = room.unreadCount != null && room.unreadCount! > 0;
    final hasFiles = room.lastMessage?.messageFiles?.isNotEmpty ?? false;

    if (isTyping) {
      return Row(
        children: [
          SizedBox(
            width: 14.w,
            height: 14.w,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
            ),
          ),
          SizedBox(width: 6.w),
          Text(
            'Typing...',
            style: TextStyle(
              fontSize: 13.sp,
              color: colorScheme.primary,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        if (hasFiles || content.isEmpty) ...[
          Icon(
            Icons.attach_file_rounded,
            size: 14.sp,
            color: colorScheme.onSurface.withValues(alpha: 0.5),
          ),
          SizedBox(width: 6.w),
          Text(
            LocaleKeys.attachment.tr(),
            style: TextStyle(
              fontSize: 13.sp,
              color: colorScheme.onSurface.withValues(alpha: 0.5),
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
        Expanded(
          child: Text(
            content,
            style: TextStyle(
              fontSize: 13.sp,
              color:
                  hasUnread
                      ? colorScheme.onSurface
                      : colorScheme.onSurface.withValues(alpha: 0.5),
              fontWeight: hasUnread ? FontWeight.w600 : FontWeight.w400,
              height: 1.2,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildUnreadBadge(ColorScheme colorScheme) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.3),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        '${room.unreadCount}',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPinButton(bool isPinned, ColorScheme colorScheme) {
    return InkWell(
      onTap: onPinToggle,
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        padding: EdgeInsets.all(6.w),
        decoration: BoxDecoration(
          color:
              isPinned
                  ? Colors.amber.withValues(alpha: 0.1)
                  : colorScheme.onSurface.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Icon(
          isPinned ? Icons.star_rounded : Icons.star_outline_rounded,
          size: 20.sp,
          color:
              isPinned
                  ? Colors.amber.shade700
                  : colorScheme.onSurface.withValues(alpha: 0.3),
        ),
      ),
    );
  }

  Widget _buildOptionsMenu(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return PopupMenuButton<String>(
      icon: Icon(
        Icons.more_horiz_rounded,
        color: colorScheme.onSurface.withValues(alpha: 0.3),
        size: 22.sp,
      ),
      padding: EdgeInsets.zero,
      constraints: BoxConstraints(minWidth: 140.w),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      onSelected: (value) {
        if (value == 'edit' && onEdit != null) {
          onEdit!();
        } else if (value == 'delete' && onDelete != null) {
          onDelete!();
        }
      },
      itemBuilder:
          (context) => [
            if (onEdit != null)
              PopupMenuItem(
                value: 'edit',
                height: 48.h,
                child: Row(
                  children: [
                    Icon(
                      Icons.edit_rounded,
                      size: 18.sp,
                      color: colorScheme.onSurface,
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      LocaleKeys.edit.tr(),
                      style: TextStyle(fontSize: 14.sp),
                    ),
                  ],
                ),
              ),
            if (onDelete != null)
              PopupMenuItem(
                value: 'delete',
                height: 48.h,
                child: Row(
                  children: [
                    Icon(
                      Icons.delete_rounded,
                      size: 18.sp,
                      color: Colors.redAccent,
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      LocaleKeys.delete.tr(),
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
    );
  }
}
