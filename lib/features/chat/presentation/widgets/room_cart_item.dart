import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:maksab/features/chat/data/models/all_rooms_response.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';

class RoomItemCard extends StatelessWidget {
  final Result room;
  final VoidCallback? onTap;
  final VoidCallback? onPinToggle;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final num? currentUserId;

  const RoomItemCard({
    super.key,
    required this.room,
    this.onTap,
    this.onPinToggle,
    this.onEdit,
    this.onDelete,
    this.currentUserId,
  });

  String _getDisplayName() {
    if (room.roomType == 'Private' && currentUserId != null) {
      try {
        // Try to find other Employee
        final otherUser = room.roomUsers.firstWhere(
          (u) => u.userId != currentUserId,
        );
        if (otherUser.userName != null && otherUser.userName!.isNotEmpty) {
          return otherUser.userName!;
        }
      } catch (_) {
        // If not found in users, check customers
        if (room.roomCustomers.isNotEmpty) {
          return room.roomCustomers.first.customerName;
        }

        // Fallback for missing other user (likely Admin)
        return LocaleKeys.unknown.tr();
      }
    }
    return room.roomName;
  }

  String _formatTimeAgo(BuildContext context, DateTime? dateTime) {
    if (dateTime == null) return '';

    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return LocaleKeys.just_now.tr();
        }
        return '${difference.inMinutes} ${LocaleKeys.m_ago.tr()}';
      }
      return '${difference.inHours} ${LocaleKeys.h_ago.tr()}';
    } else if (difference.inDays == 1) {
      return LocaleKeys.yesterday.tr();
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ${LocaleKeys.d_ago.tr()}';
    } else {
      return DateFormat('MMM d', context.locale.toString()).format(dateTime);
    }
  }

  String _formatRoomMembers() {
    final members = <String>[];

    // Add users
    for (var user in room.roomUsers) {
      if (user.userName != null) {
        members.add(user.userName!);
      }
    }

    // Add customers
    for (var customer in room.roomCustomers) {
      members.add(customer.customerName);
    }

    if (members.isEmpty) {
      return LocaleKeys.no_members.tr();
    } else if (members.length <= 3) {
      return members.join(', ');
    } else {
      return LocaleKeys.and_more.tr(
        args: [members.take(2).join(', '), (members.length - 2).toString()],
      );
    }
  }

  Color _getRoomTypeColor() {
    switch (room.roomType?.toLowerCase()) {
      case 'Group':
        return Colors.green;
      case 'Private':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _getRoomTypeLabel() {
    if (room.roomType?.toLowerCase() == 'group') {
      return LocaleKeys.group_rooms.tr();
    } else if (room.roomType?.toLowerCase() == 'private') {
      return LocaleKeys.private_rooms.tr();
    }
    return room.roomType ?? LocaleKeys.general.tr();
  }

  String _getLastMessageText() {
    if (room.lastMessage == null) return LocaleKeys.no_messages_yet.tr();

    final hasFiles = room.lastMessage!.messageFiles?.isNotEmpty ?? false;
    final hasText = room.lastMessage!.messageContent?.isNotEmpty ?? false;

    if (hasFiles && hasText) {
      return '📎 ${room.lastMessage!.messageContent}';
    } else if (hasFiles) {
      return '📎 ${LocaleKeys.attachment.tr()}';
    } else {
      return room.lastMessage!.messageContent ??
          LocaleKeys.no_messages_yet.tr();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lastMessageTime = room.lastMessage?.messageCreatedAt;
    final timeAgo = _formatTimeAgo(context, lastMessageTime);
    final lastMessageContent = _getLastMessageText();
    final members = _formatRoomMembers();
    final tagColor = _getRoomTypeColor();
    final tag = _getRoomTypeLabel();
    final isPinned = room.roomIsFavorite ?? false;
    final displayName = _getDisplayName();

    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Side - Avatar/Icon
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        tagColor.withValues(alpha: 0.8),
                        tagColor.withValues(alpha: 0.5),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Icon(
                          room.roomType?.toLowerCase() == 'private'
                              ? Icons.person
                              : Icons.group,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      if (isPinned)
                        Positioned(
                          top: 2,
                          right: 2,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: Colors.yellow.shade700,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.push_pin,
                              size: 10,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Middle - Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Room Name & Time
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              displayName,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color:
                                    Theme.of(
                                      context,
                                    ).textTheme.bodyLarge?.color,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (timeAgo.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Text(
                              timeAgo,
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.color
                                    ?.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                          // Unread count badge
                          if (room.unreadCount != null &&
                              room.unreadCount! > 0) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF00BFA5,
                                ), // Teal color like in image
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${room.unreadCount}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Last Message or Typing
                      if (room.typingUsers != null &&
                          room.typingUsers!.isNotEmpty)
                        Row(
                          children: [
                            Icon(
                              Icons.edit,
                              size: 14,
                              color: Theme.of(context).primaryColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Typing...',
                              style: TextStyle(
                                fontSize: 14,
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.w500,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          lastMessageContent.isEmpty
                              ? LocaleKeys.attachment.tr()
                              : lastMessageContent,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: Theme.of(context).textTheme.bodyMedium?.color
                                ?.withValues(alpha: 0.7),
                          ),
                        ),
                      const SizedBox(height: 6),
                      // Members & Tag
                      Row(
                        children: [
                          Icon(
                            Icons.people,
                            size: 14,
                            color: Theme.of(
                              context,
                            ).iconTheme.color?.withValues(alpha: 0.5),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              members,
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.color
                                    ?.withValues(alpha: 0.6),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: tagColor.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              tag,
                              style: TextStyle(
                                color: tagColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Right Side - Actions
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    if (onEdit != null || onDelete != null)
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_horiz, size: 22),
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        offset: const Offset(-10, 30),
                        onSelected: (value) {
                          if (value == 'edit' && onEdit != null) {
                            onEdit!();
                          } else if (value == 'delete' && onDelete != null) {
                            onDelete!();
                          }
                        },
                        itemBuilder:
                            (BuildContext context) => <PopupMenuEntry<String>>[
                              if (onEdit != null)
                                PopupMenuItem<String>(
                                  value: 'edit',
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                        color:
                                            Theme.of(context).iconTheme.color,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(LocaleKeys.edit.tr()),
                                    ],
                                  ),
                                ),
                              if (onDelete != null)
                                PopupMenuItem<String>(
                                  value: 'delete',
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        LocaleKeys.delete.tr(),
                                        style: const TextStyle(
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                      ),
                    if (onPinToggle != null)
                      IconButton(
                        onPressed: onPinToggle,
                        icon: Icon(
                          isPinned ? Icons.star : Icons.star_border,
                          color:
                              isPinned
                                  ? Colors.amber
                                  : Theme.of(
                                    context,
                                  ).iconTheme.color?.withValues(alpha: 0.4),
                          size: 22,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
