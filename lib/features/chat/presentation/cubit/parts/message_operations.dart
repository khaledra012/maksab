part of '../chat_cubit.dart';

extension MessageOperations on ChatCubit {
  Future<void> loadRoomMessages({
    required int roomId,
    bool refresh = false,
  }) async {
    _activeRoomId = roomId;
    if (!socketService.isConnected) {
      await socketService.connect();
    }

    if (refresh) {
      _roomMessages[roomId] = [];
      _roomMessagesPage[roomId] = 1;
      _roomHasMoreMessages[roomId] = true;
    }

    final currentPage = _roomMessagesPage[roomId] ?? 1;
    final hasMore = _roomHasMoreMessages[roomId] ?? true;

    if (!hasMore && !refresh) return;

    if (refresh) {
      emitState(ChatMessagesLoading(roomId: roomId));
    }

    final roomIndex = _allRooms.indexWhere((r) => r.roomId == roomId);
    if (roomIndex != -1) {
      final room = _allRooms[roomIndex];
      if ((room.unreadCount ?? 0) > 0) {
        _allRooms[roomIndex] = room.copyWith(unreadCount: 0);
      }
    }
    socketService.roomJoin(roomId);

    socketService.messageIndex(
      roomId: roomId,
      page: currentPage,
      limit: 600,
      sort: 'DESC',
    );

    _currentLoadingRoomId = roomId;
  }

  Future<void> loadMoreMessages(int roomId) async {
    final hasMore = _roomHasMoreMessages[roomId] ?? false;
    if (!hasMore) return;
    await loadRoomMessages(roomId: roomId);
  }

  void sendTextMessage({
    required int roomId,
    required String content,
    String? replyId,
  }) {
    final tempMessage = MessageResult(
      seenBy: [],
      messageId: -DateTime.now().millisecondsSinceEpoch,
      roomId: roomId,
      messageContent: content,
      messageCreatedAt: DateTime.now(),
      messageSender: null,
      messageFiles: [],
      messageReply: null,
      isPinned: false,
    );

    final existingMessages = _roomMessages[roomId] ?? [];
    existingMessages.insert(0, tempMessage);
    _roomMessages[roomId] = existingMessages;

    final currentState = state;
    if (currentState is ChatMessagesLoaded && currentState.roomId == roomId) {
      if (currentState is ChatPinnedMessagesLoaded) {
        emitState(
          ChatPinnedMessagesLoaded(
            roomId: roomId,
            messages: List.from(existingMessages),
            hasMore: currentState.hasMore,
            pinnedMessages: currentState.pinnedMessages,
            rooms: List.from(_allRooms),
            hasMoreRooms: _hasMoreRooms,
          ),
        );
      } else {
        emitState(
          ChatMessagesLoaded(
            roomId: roomId,
            messages: List.from(existingMessages),
            hasMore: currentState.hasMore,
            rooms: List.from(_allRooms),
            hasMoreRooms: _hasMoreRooms,
          ),
        );
      }
    }

    socketService.createTextMessage(
      roomId: roomId,
      content: content,
      replyId: replyId,
    );
  }

  void _emitMessageUpdate(int roomId) {
    final currentState = state;
    if (currentState is ChatMessagesLoaded && currentState.roomId == roomId) {
      final existingMessages = _roomMessages[roomId] ?? [];
      if (currentState is ChatPinnedMessagesLoaded) {
        emitState(
          ChatPinnedMessagesLoaded(
            roomId: roomId,
            messages: List.from(existingMessages),
            hasMore: currentState.hasMore,
            pinnedMessages: currentState.pinnedMessages,
            rooms: List.from(_allRooms),
            hasMoreRooms: _hasMoreRooms,
          ),
        );
      } else {
        emitState(
          ChatMessagesLoaded(
            roomId: roomId,
            messages: List.from(existingMessages),
            hasMore: currentState.hasMore,
            rooms: List.from(_allRooms),
            hasMoreRooms: _hasMoreRooms,
          ),
        );
      }
    }
  }

  void _updateUploadProgress(
    int roomId,
    int messageId,
    double progress, {
    bool isUploading = true,
  }) {
    final existingMessages = _roomMessages[roomId];
    if (existingMessages != null) {
      final index = existingMessages.indexWhere(
        (m) => m.messageId == messageId,
      );
      if (index != -1) {
        existingMessages[index] = existingMessages[index].copyWith(
          uploadProgress: progress,
          isUploading: isUploading,
        );
        _roomMessages[roomId] = existingMessages;
        _emitMessageUpdate(roomId);
      }
    }
  }

  void _syncRoomLastMessage(int roomId, {List<MessageResult>? pinnedMessages}) {
    log('🔄 Syncing last message for room $roomId');
    final roomIndex = _allRooms.indexWhere((r) => r.roomId == roomId);
    if (roomIndex == -1) {
      log('⚠️ Room $roomId not found in _allRooms list');
      return;
    }

    final messages = _roomMessages[roomId];
    final room = _allRooms[roomIndex];

    if (messages != null && messages.isNotEmpty) {
      final latest = messages.first;
      _allRooms[roomIndex] = room.copyWith(
        lastMessage: LastMessage(
          messageContent: latest.messageContent,
          messageCreatedAt: latest.messageCreatedAt,
          messageFiles: latest.messageFiles,
        ),
      );
    } else {
      if (messages != null) {
        _allRooms[roomIndex] = room.copyWith(lastMessage: null);
      }
    }

    final currentState = state;
    if (currentState is ChatMessagesLoaded && currentState.roomId == roomId) {
      if (currentState is ChatPinnedMessagesLoaded || pinnedMessages != null) {
        emitState(
          ChatPinnedMessagesLoaded(
            roomId: roomId,
            messages: List.from(_roomMessages[roomId] ?? []),
            hasMore: currentState.hasMore,
            pinnedMessages:
                pinnedMessages ??
                (currentState is ChatPinnedMessagesLoaded
                    ? currentState.pinnedMessages
                    : []),
            rooms: List.from(_allRooms),
            hasMoreRooms: _hasMoreRooms,
          ),
        );
      } else {
        emitState(
          ChatMessagesLoaded(
            roomId: roomId,
            messages: List.from(_roomMessages[roomId] ?? []),
            hasMore: currentState.hasMore,
            rooms: List.from(_allRooms),
            hasMoreRooms: _hasMoreRooms,
          ),
        );
      }
    } else if (currentState is ChatMessagesLoaded) {
      if (currentState is ChatPinnedMessagesLoaded) {
        emitState(
          ChatPinnedMessagesLoaded(
            roomId: currentState.roomId,
            messages: currentState.messages,
            hasMore: currentState.hasMore,
            pinnedMessages: currentState.pinnedMessages,
            rooms: List.from(_allRooms),
            hasMoreRooms: _hasMoreRooms,
          ),
        );
      } else {
        emitState(
          ChatMessagesLoaded(
            roomId: currentState.roomId,
            messages: currentState.messages,
            hasMore: currentState.hasMore,
            rooms: List.from(_allRooms),
            hasMoreRooms: _hasMoreRooms,
          ),
        );
      }
    } else if (currentState is ChatRoomsLoaded) {
      emitState(
        ChatRoomsLoaded(rooms: List.from(_allRooms), hasMore: _hasMoreRooms),
      );
    }
  }

  void togglePinMessage({required int messageId, required int roomId}) {
    final existingMessages = _roomMessages[roomId];
    if (existingMessages != null) {
      final index = existingMessages.indexWhere(
        (m) => m.messageId == messageId,
      );
      if (index != -1) {
        final message = existingMessages[index];
        final newIsPinned = !(message.isPinned ?? false);
        final updatedMessage = message.copyWith(isPinned: newIsPinned);

        existingMessages[index] = updatedMessage;
        _roomMessages[roomId] = existingMessages;

        final currentState = state;
        if (currentState is ChatMessagesLoaded &&
            currentState.roomId == roomId) {
          if (currentState is ChatPinnedMessagesLoaded) {
            final updatedPinnedMessages = List<MessageResult>.from(
              currentState.pinnedMessages,
            );

            if (newIsPinned) {
              if (!updatedPinnedMessages.any((m) => m.messageId == messageId)) {
                updatedPinnedMessages.insert(0, updatedMessage);
              }
            } else {
              updatedPinnedMessages.removeWhere(
                (m) => m.messageId == messageId,
              );
            }

            emitState(
              ChatPinnedMessagesLoaded(
                roomId: roomId,
                messages: List.from(existingMessages),
                hasMore: currentState.hasMore,
                pinnedMessages: updatedPinnedMessages,
                rooms: List.from(_allRooms),
                hasMoreRooms: _hasMoreRooms,
              ),
            );
          } else {
            emitState(
              ChatMessagesLoaded(
                roomId: roomId,
                messages: List.from(existingMessages),
                hasMore: currentState.hasMore,
                rooms: List.from(_allRooms),
                hasMoreRooms: _hasMoreRooms,
              ),
            );
          }
        }
      }
    }

    socketService.messageTogglePin(messageId: messageId, roomId: roomId);
  }

  void getPinnedMessages({required int roomId}) {
    socketService.messageGetAllPinned(roomId: roomId);
  }

  void deleteMessages({required List<int> messageIds}) {
    final currentState = state;
    if (currentState is ChatMessagesLoaded) {
      final roomId = currentState.roomId;
      final existingMessages = _roomMessages[roomId];

      if (existingMessages != null) {
        existingMessages.removeWhere(
          (m) => messageIds.contains(m.messageId.toInt()),
        );
        _roomMessages[roomId] = existingMessages;
        _syncRoomLastMessage(roomId);
      }
    }

    socketService.messageDelete(messageIds: messageIds);
  }
}
