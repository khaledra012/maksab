part of '../chat_cubit.dart';

extension RoomEvents on ChatCubit {
  void _handleRoomEvent(dynamic data) {
    try {
      if (data is Map<String, dynamic>) {
        final command = data['command'] as String?;
        log('Room Event Received: $command');

        if (command == 'Index') {
          _handleRoomIndexResponse(data);
        } else if (command == 'Create') {
          _handleGetOrCreateResponse(data);
        } else if (command == 'Update') {
          loadAllRooms(refresh: true);
        } else if (command == 'Favorite') {
          _handleRoomFavoriteResponse(data);
        } else if (command == 'Typing') {
          _handleTypingEvent(data);
        } else if (command == 'Notify') {
          _handleNotifyMessage(data);
        } else if (command == 'GetOrCreate') {
          _handleGetOrCreateResponse(data);
        } else if (command == 'UnreadSummary') {
          _handleUnreadSummaryResponse(data);
        }
      }
    } catch (e) {
      _roomLoadTimer?.cancel();
      emitState(ChatError('Error handling room event: $e'));
    }
  }

  void _handleGetOrCreateResponse(Map<String, dynamic> data) {
    try {
      final responseData = data['data'];
      log('GetOrCreate FULL Response: $data');

      if (responseData != null) {
        Result? room;
        try {
          if (responseData is Map<String, dynamic>) {
            if (responseData.containsKey('RoomId')) {
              room = Result.fromJson(responseData);
              log('Successfully parsed room: ${room.roomId}');
            } else {
              log('Response does not contain RoomId');
            }
          } else {
            log('Response Data is not a Map: ${responseData.runtimeType}');
          }
        } catch (e) {
          log('Error parsing room in GetOrCreate: $e');
        }

        if (room != null) {
          final now = DateTime.now();
          if (_lastSuccessRoomId == room.roomId.toInt() &&
              _lastSuccessTime != null &&
              now.difference(_lastSuccessTime!) < const Duration(seconds: 2)) {
            log(
              '🛡️ Duplicate ChatRoomGetOrCreateSuccess prevented for roomId: ${room.roomId}',
            );
            return;
          }

          _lastSuccessRoomId = room.roomId.toInt();
          _lastSuccessTime = now;

          if (!_allRooms.any((r) => r.roomId == room!.roomId)) {
            _allRooms.insert(0, room);
          }

          log('Emitting ChatRoomGetOrCreateSuccess for room ${room.roomId}');
          emitState(
            ChatRoomGetOrCreateSuccess(room: room, roomId: room.roomId.toInt()),
          );
          loadAllRooms(refresh: true);
        } else {
          log('Parsed room is null, falling back to loadAllRooms');
          loadAllRooms(refresh: true);
        }
      } else {
        log('Response Data is null');
        loadAllRooms(refresh: true);
      }
    } catch (e) {
      log('Error handling GetOrCreate response: $e');
      loadAllRooms(refresh: true);
    }
  }

  void _handleRoomIndexResponse(Map<String, dynamic> data) {
    _roomLoadTimer?.cancel();
    try {
      final response = AllRoomsResponse.fromJson(data);
      if (!response.error) {
        Result? activeRoom;
        final currentState = state;
        if (currentState is ChatMessagesLoaded) {
          try {
            activeRoom = _allRooms.firstWhere(
              (r) => r.roomId == currentState.roomId,
            );
          } catch (_) {}
        }

        log(
          '### Room Pagination Debug: Requested Page=$_roomsPage, Received Meta Page=${response.data.meta.page}, Meta NextPage=${response.data.meta.nextPage}, Meta Total=${response.data.meta.total}',
        );

        log('### Received Rooms from Backend:');
        final existingRoomIds = _allRooms.map((r) => r.roomId).toSet();
        for (var room in response.data.results) {
          log(
            ' - Room: ${room.roomName} (ID: ${room.roomId}, Created: ${room.roomCreatedAt}, LastMsg: ${room.lastMessage?.messageCreatedAt})',
          );
          if (!existingRoomIds.contains(room.roomId)) {
            _allRooms.add(room);
            existingRoomIds.add(room.roomId);
          }
        }

        if (activeRoom != null) {
          final exists = _allRooms.any((r) => r.roomId == activeRoom!.roomId);
          if (!exists) {
            _allRooms.insert(0, activeRoom);
          }
        }
        _hasMoreRooms = response.data.meta.hasNextPage;

        if (response.data.meta.nextPage > 0) {
          _roomsPage = response.data.meta.nextPage.toInt();
        } else if (_hasMoreRooms) {
          _roomsPage = (response.data.meta.page.toInt() + 1);
          if (_roomsPage <= 1) _roomsPage = 2;
        }

        _isLoadingRooms = false;

        final latestState = state;
        if (latestState is ChatPinnedMessagesLoaded) {
          emitState(
            ChatPinnedMessagesLoaded(
              roomId: latestState.roomId,
              messages: latestState.messages,
              hasMore: latestState.hasMore,
              pinnedMessages: latestState.pinnedMessages,
              rooms: List.from(_allRooms),
              hasMoreRooms: _hasMoreRooms,
            ),
          );
        } else if (latestState is ChatMessagesLoaded) {
          emitState(
            ChatMessagesLoaded(
              roomId: latestState.roomId,
              messages: latestState.messages,
              hasMore: latestState.hasMore,
              rooms: List.from(_allRooms),
              hasMoreRooms: _hasMoreRooms,
            ),
          );
        } else if (latestState is ChatMessagesLoading) {
        } else {
          emitState(
            ChatRoomsLoaded(
              rooms: List.from(_allRooms),
              hasMore: _hasMoreRooms,
            ),
          );
        }
      } else {
        _isLoadingRooms = false;
        emitState(ChatError(response.message));
      }
    } catch (e) {
      _isLoadingRooms = false;
      log('Error parsing room response: $e');
      emitState(ChatError(LocaleKeys.errorsMessage_failed_to_load_rooms.tr()));
    }
  }

  void _handleRoomFavoriteResponse(Map<String, dynamic> data) {
    try {
      final responseData = data['data'] as Map<String, dynamic>?;
      if (responseData != null) {
        final roomId = responseData['RoomId'] as int?;
        final isFavorite = responseData['Favorite'] as bool?;

        if (roomId != null && isFavorite != null) {
          loadAllRooms(refresh: true);
        }
      }
    } catch (e) {
      log('Error handling room favorite event: $e');
    }
  }

  void _handleUnreadSummaryResponse(Map<String, dynamic> data) {
    try {
      final responseData = data['data'];
      if (responseData is List) {
        for (var item in responseData) {
          if (item is Map<String, dynamic>) {
            final roomId = item['RoomId'] as int?;
            final count = item['UnreadCount'] as int?;

            if (roomId != null && count != null) {
              final index = _allRooms.indexWhere((r) => r.roomId == roomId);
              if (index != -1) {
                final room = _allRooms[index];
                if (room.unreadCount != count) {
                  _allRooms[index] = room.copyWith(unreadCount: count);
                }
              }
            }
          }
        }

        final currentState = state;
        if (currentState is ChatRoomsLoaded) {
          emitState(
            ChatRoomsLoaded(
              rooms: List.from(_allRooms),
              hasMore: currentState.hasMore,
            ),
          );
        } else if (currentState is ChatMessagesLoaded) {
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
      }
    } catch (e) {
      log('Error handling unread summary: $e');
    }
  }

  void _handleTypingEvent(Map<String, dynamic> data) {
    try {
      final responseData = data['data'] as Map<String, dynamic>?;
      if (responseData != null) {
        final roomId = responseData['RoomId'] as int?;
        final isTyping = responseData['IsTyping'] as bool?;
        final userName = responseData['UserName'] as String?;

        if (roomId != null && isTyping != null && userName != null) {
          final typingList = _typingUsers[roomId] ?? [];

          if (isTyping) {
            if (!typingList.contains(userName)) {
              typingList.add(userName);
            }
          } else {
            typingList.remove(userName);
          }

          _typingUsers[roomId] = typingList;

          final currentState = state;
          if (currentState is ChatMessagesLoaded &&
              currentState.roomId == roomId) {
            emitState(
              ChatMessagesLoaded(
                roomId: roomId,
                messages: currentState.messages,
                hasMore: currentState.hasMore,
                rooms: List.from(_allRooms),
                hasMoreRooms: _hasMoreRooms,
              ),
            );
          }
        }
      }
    } catch (e) {
      log('Error handling typing event: $e');
    }
  }

  void _handleErrorEvent(dynamic data) {
    try {
      if (data is Map<String, dynamic>) {
        final error = data['error'] as bool?;
        final message = data['message'] as String?;
        final command = data['command'] as String?;

        if (error == true && message != null && message.isNotEmpty) {
          log('❌ Error occurred - Command: $command, Message: $message');

          // If the UI is currently blocked by a loading state (shimmer),
          // we must emit an error so the screen can recover (retry / relogin).
          final currentState = state;
          final lower = message.toLowerCase();
          final isAuthExpired =
              lower.contains('credentials expired') ||
              lower.contains('re login') ||
              lower.contains('re-login') ||
              lower.contains('login');

          if (isAuthExpired) {
            // SocketService already tries to refresh token + reconnect silently.
            // Best UX: don't interrupt the conversation screen with a blocking error.
            // Instead, remember to reload the active room after reconnect.
            _requestActiveRoomReload();
            return;
          }

          if (currentState is ChatMessagesLoading ||
              currentState is ChatRoomsLoading) {
            emitState(ChatError(message));
          }
        }
      }
    } catch (e) {
      log('Error handling error event: $e');
    }
  }

  void _handleNotifyMessage(Map<String, dynamic> data) async {
    try {
      final messageData = data['data'];
      int? roomId;
      num? senderId;
      dynamic rawSenderId;
      String? senderName;

      if (messageData is Map<String, dynamic>) {
        roomId = (messageData['RoomId'] as num?)?.toInt();
        
        // Extract sender object or name/id directly
        final sender = messageData['MessageSender'] ?? messageData['Sender'];
        if (sender is Map<String, dynamic>) {
          rawSenderId = sender['UserId'] ?? sender['CustomerId'] ?? sender['Id'];
          senderName = sender['UserName'] ?? sender['CustomerName'] ?? sender['Name'];
        } else if (sender is String) {
          senderName = sender;
        } else if (sender is num) {
          rawSenderId = sender;
        }
        
        rawSenderId ??= messageData['SenderId'] ??
            messageData['CreatedBy'] ??
            messageData['SenderUserId'] ??
            messageData['SenderCustomerId'];
            
        senderName ??= messageData['SenderName'] ??
            messageData['MessageSenderName'] ??
            messageData['CreatedByName'] ??
            messageData['UserName'] ??
            messageData['CustomerName'];
      }

      if (rawSenderId != null) {
        senderId = num.tryParse(rawSenderId.toString());
      }

      if (roomId != null) {
        final currentViewedRoomId =
            _currentLoadingRoomId ??
            (state is ChatMessagesLoaded
                ? (state as ChatMessagesLoaded).roomId
                : null);

        if (currentViewedRoomId != roomId) {
          final roomIndex = _allRooms.indexWhere((r) => r.roomId == roomId);
          if (roomIndex != -1) {
            final room = _allRooms[roomIndex];
            final newCount = (room.unreadCount ?? 0) + 1;
            _allRooms[roomIndex] = room.copyWith(unreadCount: newCount);

            final currentState = state;
            if (currentState is ChatRoomsLoaded) {
              emitState(
                ChatRoomsLoaded(
                  rooms: List.from(_allRooms),
                  hasMore: currentState.hasMore,
                ),
              );
            } else if (currentState is ChatMessagesLoaded) {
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
          }
        }
      }

      // ONLY play sound if it's NOT our own message
      final currentUser = sl<LoginInfoCubit>().user;
      final currentUserId = currentUser?.id;
      final currentUserName = currentUser?.name;

      bool isOwnMessage = false;

      // 1. Check using parsed MessageResult
      try {
        if (messageData is Map<String, dynamic>) {
          final message = MessageResult.fromJson(messageData);
          final senderUserId = message.messageSender?.userId;
          if (senderUserId != null && currentUserId != null) {
            if (senderUserId.toInt() == currentUserId) {
              isOwnMessage = true;
            }
          }
          final parsedSenderName = message.messageSender?.userName;
          if (!isOwnMessage && parsedSenderName != null && currentUserName != null) {
            if (parsedSenderName.trim().toLowerCase() == currentUserName.trim().toLowerCase()) {
              isOwnMessage = true;
            }
          }
        }
      } catch (e) {
        log('Error parsing MessageResult in _handleNotifyMessage: $e');
      }

      // 2. Check using numeric ID comparison
      if (!isOwnMessage && senderId != null && currentUserId != null) {
        if (senderId.toInt() == currentUserId) {
          isOwnMessage = true;
        }
      }

      // 3. Check using raw string ID comparison
      if (!isOwnMessage && rawSenderId != null && currentUserId != null) {
        if (rawSenderId.toString().trim() == currentUserId.toString().trim()) {
          isOwnMessage = true;
        }
      }

      // 4. Check using name comparison
      if (!isOwnMessage && senderName != null && currentUserName != null && currentUserName.isNotEmpty) {
        if (senderName.trim().toLowerCase() == currentUserName.trim().toLowerCase()) {
          isOwnMessage = true;
        }
      }

      if (isOwnMessage) {
        log('🔇 Notification received for own message, skipping sound.');
      } else {
        try {
          await _audioPlayer.setAsset('assets/sounds/notification.mp3');
          await _audioPlayer.play();
        } catch (e) {
          log('⚠️ Could not play asset sound, trying fallback url: $e');
          try {
            await _audioPlayer.setUrl(
              'https://assets.mixkit.co/active_storage/sfx/2869/2869-preview.mp3',
            );
            await _audioPlayer.play();
          } catch (e2) {
            log('❌ Could not play notification sound: $e2');
          }
        }
      }

      socketService.getUnreadSummary();
    } catch (e) {
      log('Error handling notify message: $e');
    }
  }
}
