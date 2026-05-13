part of '../chat_cubit.dart';

extension MessageEvents on ChatCubit {
  void _handleMessageEvent(dynamic data) {
    try {
      if (data is Map<String, dynamic>) {
        final command = data['command'] as String?;
        final error = data['error'] as bool?;

        if (error == true) {
          _handleErrorEvent(data);
          return;
        }

        if (command == 'Index') {
          _handleMessageIndexResponse(data);
        } else if (command == 'Create') {
          _handleNewMessage(data);
        } else if (command == 'Update') {
          _handleMessageUpdate(data);
        } else if (command == 'Delete') {
          _handleMessageDelete(data);
        } else if (command == 'Pin') {
          _handleMessageUpdate(data);
        } else if (command == 'Favorite') {
          _handlePinnedMessagesResponse(data);
        } else if (command == 'Notify') {
          _handleNotifyMessage(data);
        }
      }
    } catch (e) {
      emitState(ChatError('Error handling message event: $e'));
    }
  }

  void _handleMessageIndexResponse(Map<String, dynamic> data) {
    try {
      final response = RoomMessagesResponse.fromJson(data);
      if (!response.error) {
        final query = data['query'] as Map<String, dynamic>?;
        final roomIdFromQuery = (query?['RoomId'] as num?)?.toInt();

        int? roomIdFromResults;
        if (response.data.results.isNotEmpty) {
          roomIdFromResults = response.data.results.first.roomId?.toInt();
        }

        final roomId =
            roomIdFromQuery ?? roomIdFromResults ?? _currentLoadingRoomId;

        if (roomId != null) {
          final isRefresh =
              _roomMessagesPage[roomId] == 1 ||
              _roomMessages[roomId]?.isEmpty == true;
          final existingMessages = _roomMessages[roomId] ?? [];
          final newMessages = response.data.results; // Latest first from API

          if (isRefresh) {
            existingMessages.clear();
            existingMessages.addAll(newMessages);
          } else {
            // In a newest-first list, older messages go to the end
            existingMessages.addAll(newMessages);
          }

          _roomMessages[roomId] = existingMessages;
          _roomHasMoreMessages[roomId] = response.data.meta.hasNextPage;
          _roomMessagesPage[roomId] = response.data.meta.nextPage.toInt();

          emitState(
            ChatMessagesLoaded(
              roomId: roomId,
              messages: List.from(existingMessages),
              hasMore: _roomHasMoreMessages[roomId] ?? false,
              rooms: List.from(_allRooms),
              hasMoreRooms: _hasMoreRooms,
            ),
          );

          _currentLoadingRoomId = null;
        }
      } else {
        emitState(ChatError(response.message));
      }
    } catch (e) {
      log('Error parsing message response: $e');
      emitState(
        ChatError(LocaleKeys.errorsMessage_failed_to_load_messages.tr()),
      );
    }
  }

  void _handleNewMessage(Map<String, dynamic> data) {
    try {
      log('📥 _handleNewMessage triggered with data: $data');
      final body = data['body'] as Map<String, dynamic>?;
      final messageData = data['data'] as Map<String, dynamic>?;

      final roomIdFromBody = (body?['RoomId'] as num?)?.toInt();
      final roomIdFromData = (messageData?['RoomId'] as num?)?.toInt();
      final roomId = roomIdFromBody ?? roomIdFromData;

      log('🔍 Extracted RoomId: $roomId');

      if (roomId != null && messageData != null) {
        final message = MessageResult.fromJson(messageData);
        log(
          '📝 Parsed Message Content: ${message.messageContent}, ID: ${message.messageId}',
        );

        final existingMessages = _roomMessages[roomId] ?? [];
        final exists = existingMessages.any(
          (m) => m.messageId == message.messageId,
        );

        if (exists) {
          log('⚠️ Message already exists, skipping add.');
        }

        if (!exists) {
          final optimisticIndex = existingMessages.indexWhere((m) {
            if (m.messageId.toInt() >= 0) return false;
            bool contentMatch = m.messageContent == message.messageContent;
            if (!contentMatch) {
              final mContent = m.messageContent ?? '';
              final newContent = message.messageContent ?? '';
              contentMatch = mContent == newContent;
            }
            bool fileMatch =
                m.messageFiles.isNotEmpty == message.messageFiles.isNotEmpty;
            return contentMatch && fileMatch;
          });

          if (optimisticIndex != -1) {
            existingMessages.removeAt(optimisticIndex);
          }

          existingMessages.insert(0, message); // New message at the top (bottom of UI)
          _roomMessages[roomId] = existingMessages;

          final roomIndex = _allRooms.indexWhere((r) => r.roomId == roomId);
          if (roomIndex != -1) {
            final room = _allRooms[roomIndex];
            final updatedRoom = room.copyWith(
              lastMessage: LastMessage(
                messageContent: message.messageContent,
                messageCreatedAt: message.messageCreatedAt,
                messageFiles: message.messageFiles,
              ),
            );
            _allRooms.removeAt(roomIndex);
            _allRooms.insert(0, updatedRoom);
          } else {
            loadAllRooms(refresh: true);
          }

          try {
            final currentUser = sl<LoginInfoCubit>().user;
            final isMyMessage =
                message.messageSender?.userId == currentUser?.id;

            if (!isMyMessage) {
              final currentViewedRoomId =
                  _currentLoadingRoomId ??
                  (state is ChatMessagesLoaded
                      ? (state as ChatMessagesLoaded).roomId
                      : null);

              if (currentViewedRoomId != roomId) {
                final roomIndexForCount = _allRooms.indexWhere(
                  (r) => r.roomId == roomId,
                );
                if (roomIndexForCount != -1) {
                  final r = _allRooms[roomIndexForCount];
                  final newCount = (r.unreadCount ?? 0) + 1;
                  _allRooms[roomIndexForCount] = r.copyWith(
                    unreadCount: newCount,
                  );
                }
              }
            }
          } catch (e) {
            log('Error updating unread count: $e');
          }

          _emitMessageUpdate(roomId);
        }
      }
    } catch (e) {
      log('Error handling new message: $e');
    }
  }

  void _handlePinnedMessagesResponse(Map<String, dynamic> data) {
    try {
      List<MessageResult> pinnedMessages = [];
      int? roomId;

      if (data['data'] is List) {
        final rawList = data['data'] as List;
        pinnedMessages =
            rawList
                .map((e) => MessageResult.fromJson(e as Map<String, dynamic>))
                .toList();
      } else {
        final response = RoomMessagesResponse.fromJson(data);
        if (!response.error) {
          pinnedMessages = response.data.results;
        }
      }

      if (pinnedMessages.isNotEmpty) {
        roomId = pinnedMessages.first.roomId?.toInt();
      } else {
        final query = data['query'] as Map<String, dynamic>?;
        roomId = (query?['RoomId'] as num?)?.toInt();
      }

      if (roomId == null) {
        final currentState = state;
        if (currentState is ChatMessagesLoaded) {
          roomId = currentState.roomId;
        }
      }

      if (roomId != null) {
        final roomMsgs = _roomMessages[roomId];
        if (roomMsgs != null) {
          for (var i = 0; i < roomMsgs.length; i++) {
            roomMsgs[i] = roomMsgs[i].copyWith(isPinned: false);
          }
          for (var pinnedMsg in pinnedMessages) {
            final index = roomMsgs.indexWhere(
              (m) => m.messageId == pinnedMsg.messageId,
            );
            if (index != -1) {
              if (roomMsgs[index].isDeleted != true) {
                roomMsgs[index] = roomMsgs[index].copyWith(isPinned: true);
              }
            }
          }
          _roomMessages[roomId] = roomMsgs;
        }

        final currentState = state;
        if (currentState is ChatMessagesLoaded &&
            currentState.roomId == roomId) {
          emitState(
            ChatPinnedMessagesLoaded(
              messages:
                  roomMsgs != null
                      ? List.from(roomMsgs)
                      : currentState.messages,
              roomId: roomId,
              hasMore: currentState.hasMore,
              pinnedMessages: pinnedMessages,
              rooms: List.from(_allRooms),
              hasMoreRooms: _hasMoreRooms,
            ),
          );
        }
      }
    } catch (e) {
      log('Error handling pinned messages response: $e');
      emitState(
        ChatError(LocaleKeys.errorsMessage_failed_to_load_pinned_messages.tr()),
      );
    }
  }

  void _handleMessageUpdate(Map<String, dynamic> data) {
    try {
      final messageData = data['data'] as Map<String, dynamic>?;
      if (messageData != null) {
        final roomId = (messageData['RoomId'] as num?)?.toInt();
        final messageId = messageData['MessageId'] as num?;

        if (roomId != null && messageId != null) {
          final existingMessages = _roomMessages[roomId];
          if (existingMessages != null) {
            final index = existingMessages.indexWhere(
              (m) => m.messageId == messageId,
            );
            if (index != -1) {
              final oldMessage = existingMessages[index];
              final newMessage = MessageResult.fromJson(messageData);

              final updatedMessage = oldMessage.copyWith(
                isPinned: newMessage.isPinned ?? oldMessage.isPinned,
                isDeleted: newMessage.isDeleted ?? oldMessage.isDeleted,
                messageContent:
                    newMessage.messageContent ?? oldMessage.messageContent,
                messageFiles:
                    newMessage.messageFiles.isNotEmpty
                        ? newMessage.messageFiles
                        : oldMessage.messageFiles,
              );

              existingMessages[index] = updatedMessage;
              _roomMessages[roomId] = existingMessages;

              final wasPinned = oldMessage.isPinned ?? false;
              final isNowPinned = updatedMessage.isPinned ?? false;
              if (wasPinned != isNowPinned) {
                getPinnedMessages(roomId: roomId);
              }

              _syncRoomLastMessage(roomId);
            }
          }
        }
      }
    } catch (e) {
      log('Error handling message update: $e');
    }
  }

  void _handleMessageDelete(Map<String, dynamic> data) {
    try {
      final messageData = data['data'] as Map<String, dynamic>?;
      if (messageData != null) {
        final roomId = (messageData['RoomId'] as num?)?.toInt();
        final messageIds = messageData['Messages'] as List<dynamic>?;

        if (roomId != null && messageIds != null) {
          final existingMessages = _roomMessages[roomId];
          if (existingMessages != null) {
            existingMessages.removeWhere(
              (m) => messageIds.contains(m.messageId.toInt()),
            );
            _roomMessages[roomId] = existingMessages;

            final currentState = state;
            if (currentState is ChatPinnedMessagesLoaded &&
                currentState.roomId == roomId) {
              final updatedPinnedMessages = List<MessageResult>.from(
                currentState.pinnedMessages,
              );
              updatedPinnedMessages.removeWhere(
                (m) => messageIds.contains(m.messageId.toInt()),
              );
              _syncRoomLastMessage(
                roomId,
                pinnedMessages: updatedPinnedMessages,
              );
            } else {
              _syncRoomLastMessage(roomId);
            }
          }
        }
      }
    } catch (e) {
      log('Error handling message delete: $e');
    }
  }
}
