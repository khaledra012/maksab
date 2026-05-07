import 'dart:async';
import 'dart:developer';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:maksab/core/service/socket_service.dart';
import 'package:maksab/features/chat/data/models/all_rooms_response.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:maksab/features/document/data/repositories/document_repository.dart';
import 'package:maksab/features/document/data/params/upload_file_chunk_params.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/features/chat/data/models/room_messages_response.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/core/enums/user_status.dart';
import 'package:maksab/injection_container.dart';

part 'chat_state.dart';
part 'parts/socket_handlers.dart';
part 'parts/room_events.dart';
part 'parts/message_events.dart';
part 'parts/room_operations.dart';
part 'parts/message_operations.dart';
part 'parts/upload_operations.dart';

/// A Cubit that manages the chat state, including room lists, messages,
/// real-time socket events, and file uploads.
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
  int? _activeRoomId;
  bool _reloadActiveRoomOnReconnect = false;

  // Typing indicator state
  final Map<int, List<String>> _typingUsers =
      {}; // roomId -> list of user names
  final AudioPlayer _audioPlayer = AudioPlayer();

  // Navigation Protection
  int? _lastSuccessRoomId;
  DateTime? _lastSuccessTime;

  StreamSubscription? _authErrorSubscription;

  ChatCubit({required this.socketService, required this.documentRepository})
    : super(ChatInitial()) {
    _initializeSocket();
  }

  /// Helper to allow part files to emit state
  void emitState(ChatState state) {
    if (!isClosed) {
      emit(state);
    }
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
    _authErrorSubscription = socketService.authErrorStream.listen((error) {
      if (!isClosed) emit(ChatError(error));
    });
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

  void _requestActiveRoomReload() {
    final roomId = _activeRoomId ?? _currentLoadingRoomId;
    if (roomId != null) {
      _reloadActiveRoomOnReconnect = true;
    }
  }

  void clearAllState() {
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
  }

  /// Determines if a room should be displayed as online.
  /// Group: Online if at least one other member is online.
  /// 1-to-1: Online if the other member is online.
  bool isRoomOnline(int roomId) {
    final room = getRoom(roomId);
    if (room == null) return false;

    // Check room users (employees/staff)
    final otherUsersOnline = room.roomUsers.any((u) {
      final isMe = u.userId == sl<LoginInfoCubit>().user?.id;
      return !isMe && u.userOnlineStatus == UserStatusType.online;
    });

    // Check room customers
    final otherCustomersOnline = room.roomCustomers.any((c) {
      final isMe = c.customerId == sl<LoginInfoCubit>().user?.id;
      return !isMe && c.customerOnlineStatus == UserStatusType.online;
    });

    return otherUsersOnline || otherCustomersOnline;
  }

  Result? getRoom(int roomId) {
    try {
      return _allRooms.firstWhere((r) => r.roomId == roomId);
    } catch (_) {
      return null;
    }
  }
}
