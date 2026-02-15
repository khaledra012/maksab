import 'dart:async';
import 'dart:developer';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:maksab/core/service/socket_service.dart';
import 'package:maksab/core/widgets/toast.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/features/chat/data/models/all_rooms_response.dart';
import 'package:maksab/features/chat/data/models/room_messages_response.dart';
import 'package:maksab/features/document/data/params/upload_file_chunk_params.dart';
import 'package:maksab/features/document/data/repositories/document_repository.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:easy_localization/easy_localization.dart';
part 'chat_state.dart';

@LazySingleton()
class ChatCubit extends Cubit<ChatState> {
  final SocketService socketService;
  final DocumentRepository documentRepository;

  // Room list state
  final List<Result> _allRooms = [];
  bool _isLoadingRooms = false;
  bool _hasMoreRooms = true;
  int _roomsPage = 1;
  Timer? _roomLoadTimer;

  // Message list state
  final Map<int, List<MessageResult>> _roomMessages = {};
  final Map<int, int> _roomMessagesPage = {};
  final Map<int, bool> _roomHasMoreMessages = {};
  int? _currentLoadingRoomId;

  // Typing indicator state
  final Map<int, List<String>> _typingUsers =
      {}; // roomId -> list of user names
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Navigation Protection
  int? _lastSuccessRoomId;
  DateTime? _lastSuccessTime;

  ChatCubit({required this.socketService, required this.documentRepository})
    : super(ChatInitial()) {
    _initializeSocket();
  }

  Future<void> _initializeSocket() async {
    // Connect socket if not already connected
    if (!socketService.isConnected) {
      await socketService.connect();
    }

    // Setup socket listeners for room events
    socketService.on('Room', _handleRoomEvent);

    // Setup socket listeners for message events
    socketService.on('Message', _handleMessageEvent);

    // Setup error event listener for showing toast notifications
    socketService.on('Error', _handleErrorEvent);
    socketService.on('RoomError', _handleErrorEvent);
    socketService.on('MessageError', _handleErrorEvent);

    // Setup connection status listeners
    socketService.on('connect', _handleOnConnect);
    socketService.on('disconnect', _handleOnDisconnect);
    socketService.on('connect_timeout', _handleOnConnectTimeout);
    socketService.on('connect_error', _handleOnConnectError);

    // Listen for auth errors
    // Note: Stream subscriptions are cancelled automatically when the cubit is closed if we store the subscription
    _authErrorSubscription = socketService.authErrorStream.listen((error) {
      if (!isClosed) emit(ChatError(error));
    });
  }

  void _handleOnConnect(dynamic _) {
    log('✅ Socket Connected');
    if (!isClosed) {
      emit(ChatSocketConnected());
      loadAllRooms(refresh: true);
      // Request unread summary after connection
      socketService.getUnreadSummary();
    }
  }

  void _handleOnDisconnect(dynamic _) {
    log('❌ Socket Disconnected');
    if (!isClosed) emit(ChatSocketDisconnected());
  }

  void _handleOnConnectTimeout(dynamic error) {
    if (!isClosed) {
      emit(ChatError(LocaleKeys.errorsMessage_connection_timeout.tr()));
    }
  }

  void _handleOnConnectError(dynamic error) {
    if (!isClosed) {
      emit(ChatError(LocaleKeys.errorsMessage_unable_to_connect.tr()));
    }
  }

  StreamSubscription? _authErrorSubscription;

  void sendTyping({required int roomId, required bool isTyping}) {
    socketService.roomTyping(roomId: roomId, isTyping: isTyping);
  }

  // Employee Room Management
  void createRoom({
    required String name,
    required List<int> users,
    required List<int> customers,
  }) {
    log(
      'Sending Create Room Command: Name=$name, Users=$users, Customers=$customers',
    ); // Debug log
    socketService.createRoom(name: name, users: users, customers: customers);
  }

  void updateRoom({
    required int roomId,
    required String name,
    required List<int> users,
    required List<int> customers,
  }) {
    socketService.updateRoom(
      roomId: roomId,
      name: name,
      users: users,
      customers: customers,
    );
  }

  void deleteRoom(int roomId) {
    socketService.deleteRoom(roomId: roomId);
    // Optimistic remove
    _allRooms.removeWhere((r) => r.roomId == roomId);
    final currentState = state;
    if (currentState is ChatRoomsLoaded) {
      emit(
        ChatRoomsLoaded(
          rooms: List.from(_allRooms),
          hasMore: currentState.hasMore,
        ),
      );
    } else if (currentState is ChatMessagesLoaded) {
      // Also update if we are in messages view (though usually we'd pop)
      emit(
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

  void getOrCreateRoom({
    required String otherName,
    required int otherId,
    required int currentUserId,
    required String currentUserName,
  }) {
    socketService.getOrCreateRoom(
      currentName: currentUserName,
      otherName: otherName,
      currentUserId: currentUserId,
      otherMemberId: otherId,
    );
  }

  void _handleNotifyMessage(Map<String, dynamic> data) async {
    try {
      // Optimistic Unread Count Update
      final messageData = data['data'];
      int? roomId;

      if (messageData is Map<String, dynamic>) {
        roomId = (messageData['RoomId'] as num?)?.toInt();
      } else if (messageData is String) {
        // Sometimes data is string name, message info might be elsewhere
      }

      if (roomId == null) {
        // Try finding room ID from message or other fields if available
        // This depends on the exact 'Notify' payload structure
        // Assuming 'data' contains the message object similar to 'Create' event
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

            // Emit immediately!
            final currentState = state;
            if (currentState is ChatRoomsLoaded) {
              emit(
                ChatRoomsLoaded(
                  rooms: List.from(_allRooms),
                  hasMore: currentState.hasMore,
                ),
              );
            } else if (currentState is ChatMessagesLoaded) {
              emit(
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

      // 2. Audio Indication
      try {
        // Try to play from assets
        await _audioPlayer.setAsset('assets/sounds/notification.mp3');
        await _audioPlayer.play();
      } catch (e) {
        log('⚠️ Could not play asset sound, trying fallback url: $e');
        try {
          // Fallback to a standard notification sound URL if asset missing
          await _audioPlayer.setUrl(
            'https://assets.mixkit.co/active_storage/sfx/2869/2869-preview.mp3',
          );
          await _audioPlayer.play();
        } catch (e2) {
          log('❌ Could not play notification sound: $e2');
        }
      }

      // 3. Refresh Unread Summary (Sync with server as backup)
      socketService.getUnreadSummary();
    } catch (e) {
      log('Error handling notify message: $e');
    }
  }

  void _handleRoomEvent(dynamic data) {
    try {
      if (data is Map<String, dynamic>) {
        final command = data['command'] as String?;
        log('Room Event Received: $command'); // Debug log

        if (command == 'Index') {
          _handleRoomIndexResponse(data);
        } else if (command == 'Create') {
          // Handle new room created - Reuse GetOrCreate logic to parse and emit success for navigation
          _handleGetOrCreateResponse(data);
        } else if (command == 'Update') {
          // Handle room update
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
      emit(ChatError('Error handling room event: $e'));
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
          // Protection against duplicate success states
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

          // Optimistically add to list if not present
          if (!_allRooms.any((r) => r.roomId == room!.roomId)) {
            _allRooms.insert(0, room);
          }

          log('Emitting ChatRoomGetOrCreateSuccess for room ${room.roomId}');
          emit(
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
        // preserve active room if it exists locally but not in response (e.g. newly created, not sorted to top yet)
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

        // Removed explicit clear() from here because loadAllRooms(refresh: true)
        // already clears the list before sending the request.
        // This prevents the "upper page disappear" issue if isRefresh was miscalculated.

        log('### Received Rooms from Backend:');
        for (var room in response.data.results) {
          log(
            ' - Room: ${room.roomName} (ID: ${room.roomId}, Created: ${room.roomCreatedAt}, LastMsg: ${room.lastMessage?.messageCreatedAt})',
          );
          if (!_allRooms.any((r) => r.roomId == room.roomId)) {
            _allRooms.add(room);
          }
        }

        if (activeRoom != null) {
          final exists = _allRooms.any((r) => r.roomId == activeRoom!.roomId);
          if (!exists) {
            _allRooms.insert(0, activeRoom);
          }
        }
        _hasMoreRooms = response.data.meta.hasNextPage;

        // Update _roomsPage for the next call.
        // Fallback to current page + 1 if NextPage is missing but hasNextPage is true.
        if (response.data.meta.nextPage > 0) {
          _roomsPage = response.data.meta.nextPage.toInt();
        } else if (_hasMoreRooms) {
          _roomsPage = (response.data.meta.page.toInt() + 1);
          if (_roomsPage <= 1) _roomsPage = 2; // Ensure we advance from page 1
        }

        _isLoadingRooms = false;

        final latestState = state;
        if (latestState is ChatPinnedMessagesLoaded) {
          emit(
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
          emit(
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
          emit(
            ChatRoomsLoaded(
              rooms: List.from(_allRooms),
              hasMore: _hasMoreRooms,
            ),
          );
        }
      } else {
        _isLoadingRooms = false;
        emit(ChatError(response.message));
      }
    } catch (e) {
      _isLoadingRooms = false;
      log('Error parsing room response: $e');
      emit(ChatError(LocaleKeys.errorsMessage_failed_to_load_rooms.tr()));
    }
  }

  void _handleRoomFavoriteResponse(Map<String, dynamic> data) {
    try {
      final responseData = data['data'] as Map<String, dynamic>?;
      if (responseData != null) {
        final roomId = responseData['RoomId'] as int?;
        final isFavorite = responseData['Favorite'] as bool?;

        if (roomId != null && isFavorite != null) {
          // Reload all rooms from server to get fresh data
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
          emit(
            ChatRoomsLoaded(
              rooms: List.from(_allRooms),
              hasMore: currentState.hasMore,
            ),
          );
        } else if (currentState is ChatMessagesLoaded) {
          // Also update if in messages view so back button shows correct state
          emit(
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
            // Add user to typing list if not already there
            if (!typingList.contains(userName)) {
              typingList.add(userName);
            }
          } else {
            // Remove user from typing list
            typingList.remove(userName);
          }

          _typingUsers[roomId] = typingList;

          // Emit updated state if we're viewing this room
          final currentState = state;
          if (currentState is ChatMessagesLoaded &&
              currentState.roomId == roomId) {
            emit(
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

        // Only show toast for actual errors (error: true)
        if (error == true && message != null && message.isNotEmpty) {
          // Log the error details
          log('❌ Error occurred - Command: $command, Message: $message');

          // Show visual indication via toast instead of state change
          showErorrToast(message);
        }
      }
    } catch (e) {
      log('Error handling error event: $e');
    }
  }

  void _handleMessageEvent(dynamic data) {
    try {
      if (data is Map<String, dynamic>) {
        final command = data['command'] as String?;
        final error = data['error'] as bool?;

        // If this is an error response, handle it
        if (error == true) {
          _handleErrorEvent(data);
          return;
        }

        if (command == 'Index') {
          _handleMessageIndexResponse(data);
        } else if (command == 'Create') {
          // Handle new message created (real-time update)
          _handleNewMessage(data);
        } else if (command == 'Update') {
          // Handle message update
          _handleMessageUpdate(data);
        } else if (command == 'Delete') {
          // Handle message deletion
          _handleMessageDelete(data);
        } else if (command == 'Pin') {
          // Handle message pin/unpin
          _handleMessageUpdate(data);
        } else if (command == 'Favorite') {
          // Handle getting pinned messages
          _handlePinnedMessagesResponse(data);
        } else if (command == 'Notify') {
          _handleNotifyMessage(data);
        }
      }
    } catch (e) {
      emit(ChatError('Error handling message event: $e'));
    }
  }

  void togglePinMessage({required int messageId, required int roomId}) {
    // Optimistic update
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
              // Add to pinned list if not present
              if (!updatedPinnedMessages.any((m) => m.messageId == messageId)) {
                updatedPinnedMessages.insert(0, updatedMessage);
              }
            } else {
              // Remove from pinned list
              updatedPinnedMessages.removeWhere(
                (m) => m.messageId == messageId,
              );
            }

            emit(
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
            emit(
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

  void _handlePinnedMessagesResponse(Map<String, dynamic> data) {
    try {
      List<MessageResult> pinnedMessages = [];
      int? roomId;

      // Check if data['data'] is a List (custom structure) or Map (standard structure)
      if (data['data'] is List) {
        final rawList = data['data'] as List;
        pinnedMessages =
            rawList
                .map((e) => MessageResult.fromJson(e as Map<String, dynamic>))
                .toList();
      } else {
        // Standard structure
        final response = RoomMessagesResponse.fromJson(data);
        if (!response.error) {
          pinnedMessages = response.data.results;
        }
      }

      // Determine roomId from the messages or query
      if (pinnedMessages.isNotEmpty) {
        roomId = pinnedMessages.first.roomId?.toInt();
      } else {
        // Try to get roomId from query
        final query = data['query'] as Map<String, dynamic>?;
        roomId = query?['RoomId'] as int?;
      }

      // Fallback: Use current state's roomId if available
      if (roomId == null) {
        final currentState = state;
        if (currentState is ChatMessagesLoaded) {
          roomId = currentState.roomId;
        }
      }

      if (roomId != null) {
        // Update local messages with pinned status if they exist
        final roomMsgs = _roomMessages[roomId];
        if (roomMsgs != null) {
          // First, clear all pin statuses
          for (var i = 0; i < roomMsgs.length; i++) {
            roomMsgs[i] = roomMsgs[i].copyWith(isPinned: false);
          }
          // Then, set pin status for pinned messages
          for (var pinnedMsg in pinnedMessages) {
            final index = roomMsgs.indexWhere(
              (m) => m.messageId == pinnedMsg.messageId,
            );
            if (index != -1) {
              // Only pin if message is not deleted
              if (roomMsgs[index].isDeleted != true) {
                roomMsgs[index] = roomMsgs[index].copyWith(isPinned: true);
              }
            }
          }
          _roomMessages[roomId] = roomMsgs;
        }

        // Always emit the pinned messages state, even if empty
        final currentState = state;
        if (currentState is ChatMessagesLoaded &&
            currentState.roomId == roomId) {
          emit(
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
      emit(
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
              // Merge update instead of replacing to preserve data if update is partial
              final oldMessage = existingMessages[index];
              final newMessage = MessageResult.fromJson(messageData);

              // Create merged message logic
              // If new message has null content but old didn't, assume partial update and keep old
              // This is a heuristic; verify if your backend sends full object on update
              final updatedMessage = oldMessage.copyWith(
                isPinned: newMessage.isPinned ?? oldMessage.isPinned,
                isDeleted: newMessage.isDeleted ?? oldMessage.isDeleted,
                messageContent:
                    newMessage.messageContent ?? oldMessage.messageContent,
                messageFiles:
                    newMessage.messageFiles.isNotEmpty
                        ? newMessage.messageFiles
                        : oldMessage.messageFiles,
                // Add other fields as necessary
              );

              existingMessages[index] = updatedMessage;
              _roomMessages[roomId] = existingMessages;

              // When pin status changes, refresh pinned messages list from server
              final wasPinned = oldMessage.isPinned ?? false;
              final isNowPinned = updatedMessage.isPinned ?? false;
              if (wasPinned != isNowPinned) {
                getPinnedMessages(roomId: roomId);
              }

              // Always emit state update if we're viewing this room
              final currentState = state;
              if (currentState is ChatMessagesLoaded &&
                  currentState.roomId == roomId) {
                if (currentState is ChatPinnedMessagesLoaded) {
                  // Update pinned messages list - preserve all existing pins
                  final updatedPinnedMessages = List<MessageResult>.from(
                    currentState.pinnedMessages,
                  );
                  final pinnedIndex = updatedPinnedMessages.indexWhere(
                    (m) => m.messageId == messageId,
                  );

                  if (pinnedIndex != -1) {
                    if (updatedMessage.isPinned == false) {
                      updatedPinnedMessages.removeAt(pinnedIndex);
                    } else {
                      updatedPinnedMessages[pinnedIndex] = updatedMessage;
                    }
                  } else if (updatedMessage.isPinned == true) {
                    updatedPinnedMessages.insert(0, updatedMessage);
                  }

                  emit(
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
                  emit(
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
            if (currentState is ChatMessagesLoaded &&
                currentState.roomId == roomId) {
              if (currentState is ChatPinnedMessagesLoaded) {
                // Also remove from pinned messages list
                final updatedPinnedMessages = List<MessageResult>.from(
                  currentState.pinnedMessages,
                );
                updatedPinnedMessages.removeWhere(
                  (m) => messageIds.contains(m.messageId.toInt()),
                );

                emit(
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
                emit(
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
      }
    } catch (e) {
      log('Error handling message delete: $e');
    }
  }

  @override
  Future<void> close() {
    _roomLoadTimer?.cancel();
    _authErrorSubscription?.cancel();
    _audioPlayer.dispose();

    // Clean up socket listeners using the EXACT same method references
    socketService.off('Room', _handleRoomEvent);
    socketService.off('Message', _handleMessageEvent);
    socketService.off('Error', _handleErrorEvent);
    socketService.off('connect', _handleOnConnect);
    socketService.off('disconnect', _handleOnDisconnect);
    socketService.off('connect_timeout', _handleOnConnectTimeout);
    socketService.off('connect_error', _handleOnConnectError);

    return super.close();
  }

  Future<void> loadAllRooms({bool refresh = false}) async {
    // Ensure socket is connected before loading rooms
    if (!socketService.isConnected) {
      await socketService.connect();
    }

    if (refresh) {
      log('🔄 Refreshing All Rooms (Resetting list and page to 1)');
      _isLoadingRooms = false;
      _roomsPage = 1;
      _allRooms.clear();
      _hasMoreRooms = true;
    }

    if (_isLoadingRooms) return;
    if (!_hasMoreRooms && !refresh) return;

    _isLoadingRooms = true;
    // Emit loading only if socket is already connected AND we are not in a chat
    if (socketService.isConnected) {
      final currentState = state;
      // If we are currently viewing a chat or loading one, do NOT switch global state to ChatRoomsLoading
      // Also ONLY show global loading (skeleton) if we don't have any rooms yet
      if (currentState is! ChatMessagesLoaded &&
          currentState is! ChatMessagesLoading &&
          _allRooms.isEmpty) {
        emit(ChatRoomsLoading());
      }
    }
    _roomLoadTimer?.cancel();
    _roomLoadTimer = Timer(const Duration(seconds: 10), () {
      if (!isClosed && _isLoadingRooms) {
        _isLoadingRooms = false;
        emit(const ChatError('Connection timeout. Please try again.'));
      }
    });

    // Request rooms via socket
    socketService.getAllRooms(page: _roomsPage, limit: 25);
  }

  Future<void> loadMoreRooms() async {
    if (!_hasMoreRooms || _isLoadingRooms) return;
    await loadAllRooms();
  }

  Future<void> loadRoomMessages({
    required int roomId,
    bool refresh = false,
  }) async {
    // Ensure socket is connected before loading messages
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

    // Don't set loading state if we already have messages (pagination)
    // to prevent list jumpiness or full loader replacement
    if (refresh) {
      emit(ChatMessagesLoading(roomId: roomId));
    }

    // Clear unread count locally when entering room
    final roomIndex = _allRooms.indexWhere((r) => r.roomId == roomId);
    if (roomIndex != -1) {
      final room = _allRooms[roomIndex];
      if ((room.unreadCount ?? 0) > 0) {
        _allRooms[roomIndex] = room.copyWith(unreadCount: 0);
        // We don't emit here to avoid flickering logic, relying on the loaded state emission later
        // or we can emit if we want instant feedback before loading finishes?
        // Let's rely on final state emission of this method or subsequent handler.
      }
    }
    socketService.roomJoin(roomId);

    // Use socket service to get messages via Index command
    // Use DESC sort to get newest messages first
    socketService.messageIndex(
      roomId: roomId,
      page: currentPage,
      limit: 600,
      sort: 'DESC',
    );

    // Store current room ID for response handling
    _currentLoadingRoomId = roomId;

    // Note: Response will be handled by _handleMessageIndexResponse via socket listener
  }

  Future<void> loadMoreMessages(int roomId) async {
    final hasMore = _roomHasMoreMessages[roomId] ?? false;
    if (!hasMore) return;
    await loadRoomMessages(roomId: roomId);
  }

  // ---------- Socket Message Operations ----------

  /// Sends a text message via socket
  void sendTextMessage({
    required int roomId,
    required String content,
    String? replyId,
  }) {
    // Optimistic update
    final tempMessage = MessageResult(
      seenBy: [],
      messageId:
          -DateTime.now().millisecondsSinceEpoch, // Temporary negative ID
      roomId: roomId,
      messageContent: content,
      messageCreatedAt: DateTime.now(),
      messageSender:
          null, // UI should handle null sender as "Me" or current user
      messageFiles: [],
      messageReply: null,
      isPinned: false,
    );

    // Add to local list
    final existingMessages = _roomMessages[roomId] ?? [];
    existingMessages.add(tempMessage);
    _roomMessages[roomId] = existingMessages;

    // Update State
    final currentState = state;
    if (currentState is ChatMessagesLoaded && currentState.roomId == roomId) {
      if (currentState is ChatPinnedMessagesLoaded) {
        emit(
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
        emit(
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

  void _handleMessageIndexResponse(Map<String, dynamic> data) {
    try {
      final response = RoomMessagesResponse.fromJson(data);
      if (!response.error) {
        // Get roomId from query parameter or use stored loading room ID
        final query = data['query'] as Map<String, dynamic>?;
        final roomIdFromQuery = query?['RoomId'] as int?;

        // Fallback: Try to get RoomId from the first message in results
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

          // API returns DESC (Newest...Oldest).
          // We need to display Chronological (Oldest...Newest).
          // So reverse the incoming list.
          final newMessages = response.data.results.reversed.toList();

          if (isRefresh) {
            existingMessages.clear(); // Clear for fresh load
            existingMessages.addAll(newMessages);
          } else {
            // Pagination: New messages are *older* than existing ones.
            // Since list is chronological, older messages go to the start (index 0).
            existingMessages.insertAll(0, newMessages);
          }

          _roomMessages[roomId] = existingMessages;
          _roomHasMoreMessages[roomId] = response.data.meta.hasNextPage;
          _roomMessagesPage[roomId] = response.data.meta.nextPage.toInt();

          emit(
            ChatMessagesLoaded(
              roomId: roomId,
              messages: List.from(
                existingMessages,
              ), // Create new list to force rebuild
              hasMore: _roomHasMoreMessages[roomId] ?? false,
              rooms: List.from(_allRooms),
              hasMoreRooms: _hasMoreRooms,
            ),
          );

          _currentLoadingRoomId = null;
        }
      } else {
        emit(ChatError(response.message));
      }
    } catch (e) {
      log('Error parsing message response: $e');
      emit(ChatError(LocaleKeys.errorsMessage_failed_to_load_messages.tr()));
    }
  }

  void _handleNewMessage(Map<String, dynamic> data) {
    try {
      log('📥 _handleNewMessage triggered with data: $data'); // DEBUG LOG

      // Extract roomId from body or data
      final body = data['body'] as Map<String, dynamic>?;
      final messageData = data['data'] as Map<String, dynamic>?;

      // RoomId could be in body (from create command) or in data (from response)
      // Use num? then toInt() to handle potential String/int mismatch if JSON decoder yields num
      final roomIdFromBody = (body?['RoomId'] as num?)?.toInt();
      final roomIdFromData = (messageData?['RoomId'] as num?)?.toInt();
      final roomId = roomIdFromBody ?? roomIdFromData;

      log('🔍 Extracted RoomId: $roomId'); // DEBUG LOG

      if (roomId != null && messageData != null) {
        // Parse the message from data
        final message = MessageResult.fromJson(messageData);
        log(
          '📝 Parsed Message Content: ${message.messageContent}, ID: ${message.messageId}',
        ); // DEBUG LOG

        final existingMessages = _roomMessages[roomId] ?? [];

        // Check if message already exists (avoid duplicates)
        final exists = existingMessages.any(
          (m) => m.messageId == message.messageId,
        );

        if (exists) {
          log('⚠️ Message already exists, skipping add.');
        }

        if (!exists) {
          // Find and remove ONE optimistic message if exists
          final optimisticIndex = existingMessages.indexWhere((m) {
            if (m.messageId.toInt() >= 0) return false;

            // Check if it's the same content (text)
            bool contentMatch = m.messageContent == message.messageContent;

            // Handle null vs empty string case
            if (!contentMatch) {
              final mContent = m.messageContent ?? '';
              final newContent = message.messageContent ?? '';
              contentMatch = mContent == newContent;
            }

            // Check file presence
            bool fileMatch =
                m.messageFiles.isNotEmpty == message.messageFiles.isNotEmpty;

            return contentMatch && fileMatch;
          });

          if (optimisticIndex != -1) {
            existingMessages.removeAt(optimisticIndex);
          }

          existingMessages.add(
            message,
          ); // Add at the end for chronological order
          _roomMessages[roomId] = existingMessages;

          // Update room list locally if possible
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
            // If room not found in list, reload all to sync
            loadAllRooms(refresh: true);
          }

          // Handle Unread Count Logic
          try {
            final currentUser = sl<LoginInfoCubit>().user;
            final isMyMessage =
                message.messageSender?.userId == currentUser?.id;

            // If it's NOT my message
            if (!isMyMessage) {
              final currentViewedRoomId =
                  _currentLoadingRoomId ??
                  (state is ChatMessagesLoaded
                      ? (state as ChatMessagesLoaded).roomId
                      : null);

              // If we are NOT in this room, increment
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

          // Update the current state regardless of whether room was in list
          final currentState = state;
          if (currentState is ChatMessagesLoaded &&
              currentState.roomId == roomId) {
            if (currentState is ChatPinnedMessagesLoaded) {
              emit(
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
              emit(
                ChatMessagesLoaded(
                  roomId: roomId,
                  messages: List.from(existingMessages),
                  hasMore: currentState.hasMore,
                  rooms: List.from(_allRooms),
                  hasMoreRooms: _hasMoreRooms,
                ),
              );
            }
          } else if (currentState is ChatMessagesLoaded) {
            // Updated background room list for different room
            if (currentState is ChatPinnedMessagesLoaded) {
              emit(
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
              emit(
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
            emit(
              ChatRoomsLoaded(
                rooms: List.from(_allRooms),
                hasMore: _hasMoreRooms,
              ),
            );
          }
        }
      }
    } catch (e) {
      log('Error handling new message: $e');
    }
  }

  /// Sends a file message via socket
  Future<void> sendFileMessage({
    required int roomId,
    required String tempId,
    required int totalFiles,
    required List<String> filePaths,
    String? replyId,
  }) async {
    // 1. Create Optimistic Message on Client
    final tempMessageId = -DateTime.now().millisecondsSinceEpoch;
    final tempMessage = MessageResult(
      messageId: tempMessageId,
      roomId: roomId,
      messageContent: null,
      messageCreatedAt: DateTime.now(),
      messageSender: null, // "Me"
      messageFiles:
          filePaths.map((path) {
            return MessageFile(
              fileId: 0,
              fileName: path.split('/').last,
              originalName: path.split('/').last,
              filePath: path,
              fileType: path.split('.').last,
            );
          }).toList(),
      messageReply: null, // Handle reply if needed locally
      seenBy: [],
      isUploading: true,
      uploadProgress: 0.0,
    );

    // Add to local list
    final existingMessages = _roomMessages[roomId] ?? [];
    existingMessages.add(tempMessage);
    _roomMessages[roomId] = existingMessages;

    // Emit State
    _emitMessageUpdate(roomId);

    // 2. Create Message on Server (Optimistic/Placeholder)
    socketService.createFileMessage(
      roomId: roomId,
      tempId: tempId,
      totalFiles: totalFiles,
      replyId: replyId,
    );

    // 3. Upload Files
    int totalChunksAllFiles = 0;
    int uploadedChunksAllFiles = 0;

    // Calculate total chunks for all files first for accurate progress
    for (final filePath in filePaths) {
      final file = File(filePath);
      final fileSize = await file.length();
      totalChunksAllFiles += (fileSize / (1024 * 1024)).ceil();
    }
    if (totalChunksAllFiles == 0) totalChunksAllFiles = 1; // Prevent div by 0

    for (final filePath in filePaths) {
      await uploadFile(
        File(filePath),
        tempId,
        roomId,
        onChunkUploaded: () {
          uploadedChunksAllFiles++;
          final progress = uploadedChunksAllFiles / totalChunksAllFiles;
          _updateUploadProgress(roomId, tempMessageId, progress);
        },
      );
    }

    // 4. Mark as done locally (socket update will eventually replace this)
    _updateUploadProgress(roomId, tempMessageId, 1.0, isUploading: false);
  }

  /// Sends a mixed message (text + files) via socket
  Future<void> sendMixedMessage({
    required int roomId,
    required String content,
    required String tempId,
    required int totalFiles,
    required List<String> filePaths,
    String? replyId,
  }) async {
    // 1. Create Optimistic Message on Client
    final tempMessageId = -DateTime.now().millisecondsSinceEpoch;
    final tempMessage = MessageResult(
      messageId: tempMessageId,
      roomId: roomId,
      messageContent: content,
      messageCreatedAt: DateTime.now(),
      messageSender: null, // "Me"
      messageFiles:
          filePaths.map((path) {
            return MessageFile(
              fileId: 0,
              fileName: path.split('/').last,
              originalName: path.split('/').last,
              filePath: path,
              fileType: path.split('.').last,
            );
          }).toList(),
      messageReply: null,
      seenBy: [],
      isUploading: true,
      uploadProgress: 0.0,
    );

    // Add to local list
    final existingMessages = _roomMessages[roomId] ?? [];
    existingMessages.add(tempMessage);
    _roomMessages[roomId] = existingMessages;

    // Emit State
    _emitMessageUpdate(roomId);

    // 2. Create Message on Server
    socketService.createMixedMessage(
      roomId: roomId,
      content: content,
      tempId: tempId,
      totalFiles: totalFiles,
      replyId: replyId,
    );

    // 3. Upload Files
    int totalChunksAllFiles = 0;
    int uploadedChunksAllFiles = 0;

    for (final filePath in filePaths) {
      final file = File(filePath);
      final fileSize = await file.length();
      totalChunksAllFiles += (fileSize / (1024 * 1024)).ceil();
    }
    if (totalChunksAllFiles == 0) totalChunksAllFiles = 1;

    for (final filePath in filePaths) {
      await uploadFile(
        File(filePath),
        tempId,
        roomId,
        onChunkUploaded: () {
          uploadedChunksAllFiles++;
          final progress = uploadedChunksAllFiles / totalChunksAllFiles;
          _updateUploadProgress(roomId, tempMessageId, progress);
        },
      );
    }

    // 4. Mark as done locally
    _updateUploadProgress(roomId, tempMessageId, 1.0, isUploading: false);
  }

  void _emitMessageUpdate(int roomId) {
    final currentState = state;
    if (currentState is ChatMessagesLoaded && currentState.roomId == roomId) {
      final existingMessages = _roomMessages[roomId] ?? [];
      if (currentState is ChatPinnedMessagesLoaded) {
        emit(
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
        emit(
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

  Future<void> uploadFile(
    File file,
    String tempId,
    int roomId, {
    void Function()? onChunkUploaded,
  }) async {
    const int chunkSize = 1024 * 1024; // 1MB
    final fileSize = await file.length();
    final totalChunks = (fileSize / chunkSize).ceil();
    final fileName = file.path.split('/').last;
    final uploadId = generateUploadId(fileName);

    // Create temporary directory for chunks
    final tempDir = await getTemporaryDirectory();
    final chunksDir = Directory('${tempDir.path}/chunks_${uploadId}_$tempId');
    if (!await chunksDir.exists()) {
      await chunksDir.create(recursive: true);
    }

    try {
      // Split and Upload
      final fileStream = file.openRead();
      int chunkIndex = 0;
      List<int> buffer = [];

      await for (final data in fileStream) {
        buffer.addAll(data);

        while (buffer.length >= chunkSize) {
          final chunkData = buffer.sublist(0, chunkSize);
          buffer = buffer.sublist(chunkSize);
          await processAndUploadChunk(
            chunksDir,
            chunkIndex,
            chunkData,
            uploadId,
            tempId,
            totalChunks,
          );
          onChunkUploaded?.call();
          chunkIndex++;
        }
      }

      // Last chunk
      if (buffer.isNotEmpty) {
        await processAndUploadChunk(
          chunksDir,
          chunkIndex,
          buffer,
          uploadId,
          tempId,
          totalChunks,
          isLast: true,
        );
        onChunkUploaded?.call();
      } else if (totalChunks == 0) {
        // Handle empty file?
      }

      // 3. Merge Chunks via Socket
      socketService.messageMergeChunk(
        uploadId: uploadId.toString(),
        totalChunks: totalChunks.toString(),
        fileName: fileName,
        tempId: tempId,
        roomId: roomId,
      );
    } catch (e) {
      log('Error uploading file $fileName: $e');
      // Handle upload error (maybe show toast)
    } finally {
      if (await chunksDir.exists()) {
        await chunksDir.delete(recursive: true);
      }
    }
  }

  Future<void> processAndUploadChunk(
    Directory chunksDir,
    int chunkIndex,
    List<int> data,
    int uploadId,
    String tempId,
    int totalChunks, {
    bool isLast = false,
  }) async {
    final chunkFile = File('${chunksDir.path}/chunk_$chunkIndex');
    await chunkFile.writeAsBytes(data);

    final params = UploadFileChunkParams(
      isLast: isLast || (chunkIndex == totalChunks - 1),
      chunk: chunkFile,
      uploadId: uploadId,
      chunkIndex: chunkIndex,
      tempId: tempId,
    );

    final result = await documentRepository.uploadFileChunk(params);
    result.fold((l) => throw Exception(l.message), (r) => null);
  }

  int generateUploadId(String fileName) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '$fileName-$timestamp'.hashCode;
  }

  /// Marks messages as read via socket
  // void markMessagesAsRead({
  //   required int roomId,
  //   int? messageId,
  //   bool isAll = false,
  // }) {
  //   socketService.messageRead(
  //     roomId: roomId,
  //     messageId: messageId,
  //     isAll: isAll,
  //   );
  // }

  /// Deletes messages via socket
  void deleteMessages({required List<int> messageIds}) {
    // Optimistic update
    // We don't know the room ID directly here without searching or having it passed.
    // However, usually delete happens in the context of the active room.
    // We can iterate occupied rooms or check current state.

    final currentState = state;
    if (currentState is ChatMessagesLoaded) {
      final roomId = currentState.roomId;
      final existingMessages = _roomMessages[roomId];

      if (existingMessages != null) {
        existingMessages.removeWhere(
          (m) => messageIds.contains(m.messageId.toInt()),
        );
        _roomMessages[roomId] = existingMessages;

        emit(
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

    socketService.messageDelete(messageIds: messageIds);
  }

  /// Joins a room via socket
  void joinRoom(int roomId) {
    socketService.roomJoin(roomId);
  }

  /// Leaves a room via socket
  void leaveRoom(int roomId) {
    socketService.roomLeave(roomId);
  }

  /// Gets a room by ID from the loaded rooms
  Result? getRoom(int roomId) {
    try {
      return _allRooms.firstWhere((r) => r.roomId == roomId);
    } catch (e) {
      return null;
    }
  }

  /// Sends typing status for a room
  void sendTypingStatus({required int roomId, required bool isTyping}) {
    socketService.roomTyping(roomId: roomId, isTyping: isTyping);
  }

  /// Gets list of users currently typing in a room
  List<String> getTypingUsers(int roomId) {
    return _typingUsers[roomId] ?? [];
  }

  /// Clears typing status for a room (useful when leaving a room)
  void clearTypingStatus(int roomId) {
    _typingUsers[roomId] = [];
  }

  void markRoomAsRead(int roomId) {
    // Optimistically clear unread count
    final index = _allRooms.indexWhere((r) => r.roomId == roomId);
    if (index != -1) {
      _allRooms[index] = _allRooms[index].copyWith(unreadCount: 0);
      final currentState = state;
      if (currentState is ChatRoomsLoaded) {
        emit(
          ChatRoomsLoaded(
            rooms: List.from(_allRooms),
            hasMore: currentState.hasMore,
          ),
        );
      }
    }
    socketService.messageRead(roomId: roomId, isAll: true);
  }

  void clearAllState() {
    log('🧹 Clearing all chat state...');

    // Clear all internal state
    _allRooms.clear();
    _roomMessages.clear();
    _roomMessagesPage.clear();
    _roomHasMoreMessages.clear();
    _typingUsers.clear();

    // Reset pagination
    _isLoadingRooms = false;
    _hasMoreRooms = true;
    _roomsPage = 1;
    _currentLoadingRoomId = null;

    // Cancel timers
    _roomLoadTimer?.cancel();

    // Disconnect socket
    socketService.disconnect();

    // Reset to initial state
    emit(ChatInitial());

    log('✅ Chat state cleared');
  }
}
