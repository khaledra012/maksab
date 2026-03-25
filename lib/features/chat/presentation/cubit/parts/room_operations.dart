part of '../chat_cubit.dart';

extension RoomOperations on ChatCubit {
  Future<void> loadAllRooms({bool refresh = false}) async {
    if (!socketService.isConnected) {
      await socketService.connect();
    }

    if (refresh) {
      _isLoadingRooms = false;
      _roomsPage = 1;
      _allRooms.clear();
      _hasMoreRooms = true;
    }

    if (_isLoadingRooms) return;
    if (!_hasMoreRooms && !refresh) return;

    _isLoadingRooms = true;
    if (socketService.isConnected) {
      final currentState = state;
      if (currentState is! ChatMessagesLoaded &&
          currentState is! ChatMessagesLoading &&
          _allRooms.isEmpty) {
        emitState(ChatRoomsLoading());
      }
    }
    _roomLoadTimer?.cancel();
    _roomLoadTimer = Timer(const Duration(seconds: 10), () {
      if (!isClosed && _isLoadingRooms) {
        _isLoadingRooms = false;
        emitState(const ChatError('Connection timeout. Please try again.'));
      }
    });

    socketService.getAllRooms(page: _roomsPage, limit: 25);
  }

  Future<void> loadMoreRooms() async {
    if (!_hasMoreRooms || _isLoadingRooms) return;
    await loadAllRooms();
  }

  void createRoom({
    required String name,
    required List<int> users,
    required List<int> customers,
  }) {
    log(
      'Sending Create Room Command: Name=$name, Users=$users, Customers=$customers',
    );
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
    _allRooms.removeWhere((r) => r.roomId == roomId);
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

  void joinRoom(int roomId) {
    socketService.roomJoin(roomId);
  }

  void leaveRoom(int roomId) {
    socketService.roomLeave(roomId);
  }

  Result? getRoom(int roomId) {
    try {
      return _allRooms.firstWhere((r) => r.roomId == roomId);
    } catch (e) {
      return null;
    }
  }

  void sendTyping({required int roomId, required bool isTyping}) {
    socketService.roomTyping(roomId: roomId, isTyping: isTyping);
  }

  void sendTypingStatus({required int roomId, required bool isTyping}) {
    socketService.roomTyping(roomId: roomId, isTyping: isTyping);
  }

  List<String> getTypingUsers(int roomId) {
    return _typingUsers[roomId] ?? [];
  }

  void clearTypingStatus(int roomId) {
    _typingUsers[roomId] = [];
  }

  void markRoomAsRead(int roomId) {
    final index = _allRooms.indexWhere((r) => r.roomId == roomId);
    if (index != -1) {
      _allRooms[index] = _allRooms[index].copyWith(unreadCount: 0);
      final currentState = state;
      if (currentState is ChatRoomsLoaded) {
        emitState(
          ChatRoomsLoaded(
            rooms: List.from(_allRooms),
            hasMore: currentState.hasMore,
          ),
        );
      }
    }
    socketService.messageRead(roomId: roomId, isAll: true);
  }
}
