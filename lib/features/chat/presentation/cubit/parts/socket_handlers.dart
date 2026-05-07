part of '../chat_cubit.dart';

extension SocketHandlers on ChatCubit {
  void _handleOnConnect(dynamic _) {
    log('✅ Socket Connected');
    if (!isClosed) {
      emitState(ChatSocketConnected());
      loadAllRooms(refresh: true);
      socketService.getUnreadSummary();

      // If we were in a conversation when the token expired / socket reconnected,
      // retry loading that room automatically for better UX.
      if (_reloadActiveRoomOnReconnect) {
        final roomId = _activeRoomId ?? _currentLoadingRoomId;
        _reloadActiveRoomOnReconnect = false;
        if (roomId != null) {
          loadRoomMessages(roomId: roomId, refresh: true);
        }
      }
    }
  }

  void _handleOnDisconnect(dynamic _) {
    log('❌ Socket Disconnected');
    if (!isClosed) emitState(ChatSocketDisconnected());
  }

  void _handleOnConnectTimeout(dynamic error) {
    if (!isClosed) {
      emitState(ChatError(LocaleKeys.errorsMessage_connection_timeout.tr()));
    }
  }

  void _handleOnConnectError(dynamic error) {
    if (!isClosed) {
      emitState(ChatError(LocaleKeys.errorsMessage_unable_to_connect.tr()));
    }
  }
}
