import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';

/// App bar for conversation screen
class ConversationAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final int roomId;
  final String roomName;
  final bool isSelectionMode;
  final int selectedCount;
  final VoidCallback onToggleSelectionMode;
  final VoidCallback onDeleteSelected;
  final VoidCallback onShowRoomInfo;
  final VoidCallback onShowPinnedMessages;

  const ConversationAppBar({
    super.key,
    required this.roomId,
    required this.roomName,
    required this.isSelectionMode,
    required this.selectedCount,
    required this.onToggleSelectionMode,
    required this.onDeleteSelected,
    required this.onShowRoomInfo,
    required this.onShowPinnedMessages,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (isSelectionMode) {
      return AppBar(
        backgroundColor: theme.colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: onToggleSelectionMode,
        ),
        title: Text('$selectedCount ${LocaleKeys.selected.tr()}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: onDeleteSelected,
          ),
        ],
      );
    }

    return AppBar(
      backgroundColor: theme.colorScheme.surface,
      elevation: 0,
      title: InkWell(
        onTap: onShowRoomInfo,
        borderRadius: BorderRadius.circular(16),
        child: Row(
          children: [
            const CircleAvatar(radius: 18, child: Icon(Icons.person, size: 18)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    roomName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  BlocBuilder<ChatCubit, ChatState>(
                    builder: (context, state) {
                      final cubit = context.read<ChatCubit>();
                      final isOnline = cubit.isRoomOnline(roomId);

                      return Text(
                        isOnline
                            ? LocaleKeys.online.tr()
                            : LocaleKeys.offline.tr(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color:
                              isOnline ? const Color(0xFF4CAF50) : Colors.grey,
                        ),
                        maxLines: 1,
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.push_pin, color: AppColors.orange),
          onPressed: onShowPinnedMessages,
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'select') onToggleSelectionMode();
            if (value == 'info') onShowRoomInfo();
          },
          itemBuilder:
              (context) => [
                PopupMenuItem(
                  value: 'select',
                  child: Text(LocaleKeys.select_messages.tr()),
                ),
                PopupMenuItem(
                  value: 'info',
                  child: Text(LocaleKeys.room_info.tr()),
                ),
              ],
        ),
      ],
    );
  }
}
