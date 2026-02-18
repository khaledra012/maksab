// ignore_for_file: library_prefixes

import 'dart:async';
import 'dart:developer';
import 'package:injectable/injectable.dart';
import 'package:maksab/core/flavors/flavors_config.dart';
import 'package:maksab/core/usecases/usecases.dart';
import 'package:maksab/features/auth/domain/usecases/getters/get_user_refresh_token_usecase.dart';
import 'package:maksab/features/auth/domain/usecases/getters/get_user_token_usecase.dart';
import 'package:maksab/features/auth/domain/usecases/setters/set_user_token_usecase.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/features/auth/presentation/pages/login_screen.dart';
import 'package:maksab/injection_container.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import 'package:dio/dio.dart';

@LazySingleton()
class SocketService {
  final GetUserTokenUseCase getUserTokenUseCase;

  SocketService(this.getUserTokenUseCase);
  IO.Socket? socket;
  bool _isConnected = false;
  bool _isConnecting = false;
  bool _isDisposed = false;
  String? currentToken;
  final _authErrorController = StreamController<String>.broadcast();
  final _connectionStateController = StreamController<bool>.broadcast();
  final _tokenExpiredController = StreamController<void>.broadcast();
  Timer? _reconnectionTimer;
  Timer? _heartbeatTimer;
  Timer? _connectionCheckTimer;
  int _reconnectionAttempts = 0;
  static const int _maxReconnectionAttempts = 10;
  static const Duration _baseReconnectionDelay = Duration(seconds: 2);
  static const Duration _heartbeatInterval = Duration(seconds: 30);
  static const Duration _connectionCheckInterval = Duration(seconds: 5);
  DateTime? lastSuccessfulConnection;
  bool _tokenRefreshInProgress = false;
  final Map<String, List<Function(dynamic)>> _externalListeners = {};
  Stream<String> get authErrorStream => _authErrorController.stream;
  Stream<bool> get connectionStateStream => _connectionStateController.stream;
  Stream<void> get tokenExpiredStream => _tokenExpiredController.stream;
  bool get isConnected => _isConnected && socket?.connected == true;

  Future<void> connect({bool forceReconnect = false}) async {
    if (_isDisposed) {
      return;
    }
    // Prevent multiple simultaneous connection attempts
    if (_isConnecting) {
      await _waitForConnectionAttempt();
      return;
    }
    try {
      _isConnecting = true;
      if (_isConnected && socket?.connected == true && !forceReconnect) {
        _isConnecting = false;
        return;
      }
      // Clean up old socket
      await _cleanupSocket();
      // Get fresh token
      final token = await _getAuthToken();
      if (token == null) {
        _handleAuthFailure();
        return;
      }
      currentToken = token;
      final baseUrl = FlavorConfig.instance.variables['baseUrl'] as String;
      final socketUrl = Uri.parse(baseUrl).origin;

      // Create new socket instance
      socket = IO.io(
        socketUrl,
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .enableForceNew()
            .setPath('/v1/ws')
            .disableAutoConnect()
            .enableReconnection()
            .setExtraHeaders({'Authorization': token})
            .setReconnectionAttempts(3)
            .setReconnectionDelay(2000)
            .setReconnectionDelayMax(5000)
            .setTimeout(15000)
            .build(),
      );

      _setupSocketListeners();
      socket!.connect();
      final connected = await _waitForConnection();
      if (!connected) {
        _handleConnectionFailure();
      }
    } catch (e) {
      _handleConnectionFailure();
    } finally {
      _isConnecting = false;
    }
  }

  Future<void> _cleanupSocket() async {
    if (socket != null) {
      try {
        socket!.clearListeners();
        socket!.disconnect();
        socket!.dispose();
      } catch (__) {}
      socket = null;
      _isConnected = false;
    }
  }

  Future<String?> _getAuthToken() async {
    try {
      final tokenResult = await getUserTokenUseCase(NoParams());
      return tokenResult.fold(
        (l) => null,
        (r) => r?.isNotEmpty == true ? r : null,
      );
    } catch (e) {
      return null;
    }
  }

  void _handleAuthFailure() async {
    _isConnecting = false;
    _isConnected = false;
    _authErrorController.add("Authentication failed. Please login again.");
    _tokenExpiredController.add(null);

    // Clear session and redirect to login
    sl<LoginInfoCubit>().clearCachedData();
    await cacheService.clearAll();

    Future.microtask(() {
      appNavigator.popUtill(screen: const LoginScreen());
    });
  }

  Future<bool> _waitForConnection({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final completer = Completer<bool>();
    Timer? timeoutTimer;
    void complete(bool success) {
      if (!completer.isCompleted) {
        timeoutTimer?.cancel();
        completer.complete(success);
      }
    }

    final subscription = connectionStateStream.listen((connected) {
      if (connected) complete(true);
    });
    timeoutTimer = Timer(timeout, () => complete(false));
    final result = await completer.future;
    await subscription.cancel();
    return result;
  }

  Future<void> _waitForConnectionAttempt({
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final start = DateTime.now();
    while (_isConnecting && DateTime.now().difference(start) < timeout) {
      await Future.delayed(Duration(milliseconds: 100));
    }
  }

  void _setupSocketListeners() {
    if (socket == null) return;
    socket!.on('connect', (_) {
      _isConnected = true;
      _isConnecting = false;
      _reconnectionAttempts = 0;
      lastSuccessfulConnection = DateTime.now();
      _reconnectionTimer?.cancel();
      _connectionStateController.add(true);
      _startHeartbeat();
      _startConnectionCheck();
    });

    socket!.on('disconnect', (reason) {
      final wasConnected = _isConnected;
      _isConnected = false;
      _isConnecting = false;
      _stopTimers();
      _connectionStateController.add(false);
      // Don't auto-reconnect if manually disconnected
      if (reason != 'io client disconnect' && wasConnected && !_isDisposed) {
        _scheduleReconnection();
      }
    });

    socket!.on('connect_error', (error) {
      _isConnected = false;
      _isConnecting = false;
      _connectionStateController.add(false);
      if (_isAuthError(error)) {
        _handleTokenExpiration();
      } else {
        _handleConnectionFailure();
      }
    });

    socket!.on('error', (data) {
      _handleErrorResponse(data);
    });

    socket!.on('Error', (data) {
      log('❌ Error event: $data');
      _handleErrorResponse(data);
    });

    socket!.on('RoomError', (data) {
      log('❌ Room error: $data');
      _handleErrorResponse(data);
    });

    socket!.on('MessageError', (data) {
      log('❌ Message error: $data');
      _handleErrorResponse(data);
    });

    socket!.on('pong', (_) {
      log('💓 Heartbeat received');
    });

    // Re-register external listeners
    _externalListeners.forEach((event, handlers) {
      for (final handler in handlers) {
        socket!.on(event, handler);
      }
    });
  }

  bool _isAuthError(dynamic error) {
    final errorStr = error.toString().toLowerCase();
    return errorStr == 'unauthorized' ||
        errorStr == '401' ||
        errorStr.contains('credentials expired') ||
        errorStr.contains('authentication failed');
  }

  void _handleErrorResponse(dynamic data) {
    if (data == null) return;

    bool isAuthError = false;
    final dataStr = data.toString().toLowerCase();

    if (data is Map) {
      final code = data['code'];
      final status = data['status']?.toString().toLowerCase();
      final message = data['message']?.toString().toLowerCase();

      // Check for explicit 401 status or code
      if (code == 401 || status == 'unauthorized') {
        isAuthError = true;
      } else if (message != null) {
        // Check message content reasonably
        isAuthError =
            message.contains("credentials expired") ||
            message.contains("authentication failed") ||
            message == "unauthorized";
      }
    } else {
      // Fallback for non-map data: be stricter with "401" and "unauthorized"
      isAuthError =
          dataStr == "unauthorized" ||
          dataStr == "401" ||
          dataStr.contains("credentials expired") ||
          dataStr.contains("authentication failed");
    }

    if (isAuthError) {
      log('🔑 Authentication error detected');
      _handleTokenExpiration();
    } else if (dataStr.contains("network") || dataStr.contains("timeout")) {
      log('⚠️ Network error detected');
      _handleConnectionFailure();
    }
  }

  void _handleTokenExpiration() async {
    if (_tokenRefreshInProgress || _isDisposed) {
      return;
    }
    _tokenRefreshInProgress = true;
    _stopTimers();

    try {
      final newToken = await _refreshToken();

      if (newToken != null && newToken.isNotEmpty) {
        await sl<SetUserTokenUseCase>()(newToken);
        currentToken = newToken;
        _tokenRefreshInProgress = false;
        // Small delay before reconnecting
        await Future.delayed(Duration(milliseconds: 500));
        await connect(forceReconnect: true);
      } else {
        _handleAuthFailure();
        disconnect();
      }
    } catch (e) {
      _handleAuthFailure();
      disconnect();
    } finally {
      _tokenRefreshInProgress = false;
    }
  }

  Future<String?> _refreshToken() async {
    try {
      final result = await sl<GetUserRefreshTokenUsecase>()(NoParams());
      final refreshToken = result.fold((l) => null, (r) => r);

      if (refreshToken == null || refreshToken.isEmpty) {
        return null;
      }

      final dio = Dio();
      dio.options.connectTimeout = const Duration(seconds: 15);
      dio.options.receiveTimeout = const Duration(seconds: 15);
      final response = await dio.patch(
        '${FlavorConfig.instance.variables['baseUrl']}client/refresh',
        data: {'Token': refreshToken},
        options: Options(validateStatus: (_) => true),
      );
      if (response.statusCode == 200 && response.data?['data'] != null) {
        return response.data['data']['CustomerAccessToken'];
      }
      log('❌ Refresh failed: ${response.statusCode}');
      return null;
    } catch (e) {
      log('❌ Token refresh error: $e');
      return null;
    }
  }

  void _handleConnectionFailure() {
    if (_isDisposed) return;
    _scheduleReconnection();
  }

  void _scheduleReconnection() {
    if (_isDisposed || _tokenRefreshInProgress) {
      return;
    }

    if (_reconnectionAttempts >= _maxReconnectionAttempts) {
      log('❌ Max reconnection attempts reached');
      _authErrorController.add(
        "Connection lost. Please check your internet connection.",
      );
      return;
    }

    _reconnectionTimer?.cancel();

    // Exponential backoff with jitter
    final delaySeconds =
        _baseReconnectionDelay.inSeconds *
        (1 << _reconnectionAttempts.clamp(0, 5));
    final delay = Duration(seconds: delaySeconds);

    log(
      '⏰ Reconnecting in ${delay.inSeconds}s (attempt ${_reconnectionAttempts + 1})',
    );

    _reconnectionTimer = Timer(delay, () {
      _reconnectionAttempts++;
      log('🔄 Reconnection attempt #$_reconnectionAttempts');
      connect(forceReconnect: true);
    });
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer.periodic(_heartbeatInterval, (timer) {
      if (!_isConnected || socket?.connected != true) {
        log('💔 Heartbeat failed - connection lost');
        timer.cancel();
        _handleConnectionFailure();
        return;
      }

      try {
        socket!.emit('ping');
        log('💓 Heartbeat sent');
      } catch (e) {
        log('❌ Heartbeat error: $e');
        timer.cancel();
        _handleConnectionFailure();
      }
    });
  }

  void _startConnectionCheck() {
    _connectionCheckTimer?.cancel();
    _connectionCheckTimer = Timer.periodic(_connectionCheckInterval, (timer) {
      if (socket?.connected != true && _isConnected) {
        log('⚠️ Connection check failed - state mismatch');
        _isConnected = false;
        _connectionStateController.add(false);
        timer.cancel();
        _handleConnectionFailure();
      }
    });
  }

  void _stopTimers() {
    _reconnectionTimer?.cancel();
    _heartbeatTimer?.cancel();
    _connectionCheckTimer?.cancel();
  }

  Future<void> ensureConnection() async {
    if (_isDisposed) {
      throw Exception('Socket service is disposed');
    }

    if (isConnected) return;

    log('⚠️ Ensuring connection...');
    await connect(forceReconnect: true);

    // Wait for connection with timeout
    final connected = await _waitForConnection(timeout: Duration(seconds: 10));

    if (!connected) {
      log('❌ Failed to ensure connection');
      throw Exception('Failed to establish socket connection');
    }
  }

  Future<void> sendRoomCommand(
    String command,
    Map<String, dynamic> query, {
    Map<String, dynamic>? body,
  }) async {
    try {
      await ensureConnection();
      log('📤 Sending Room command: $command');
      socket!.emit("Room", {"command": command, "query": query, "body": body});
    } catch (e) {
      log('❌ Error sending room command: $e');
      rethrow;
    }
  }

  Future<void> sendMessageCommand({
    required String command,
    Map<String, dynamic>? query,
    Map<String, dynamic>? body,
  }) async {
    try {
      await ensureConnection();
      socket!.emit("Message", {
        "command": command,
        if (query != null) "query": query,
        if (body != null) "body": body,
      });
    } catch (e) {
      log('❌ Error sending message command: $e');
      rethrow;
    }
  }

  void disconnect() {
    log('🔌 Disconnecting socket...');
    _stopTimers();
    _reconnectionAttempts = 0;

    if (socket != null) {
      try {
        socket!.clearListeners();
        socket!.disconnect();
        socket!.dispose();
      } catch (e) {
        log('⚠️ Error during disconnect: $e');
      }
      socket = null;
    }

    _isConnected = false;
    _isConnecting = false;
    _connectionStateController.add(false);
  }

  void dispose() {
    log('🗑️ Disposing socket service...');
    _isDisposed = true;
    disconnect();
    _authErrorController.close();
    _connectionStateController.close();
    _tokenExpiredController.close();
  }

  void on(String event, Function(dynamic) handler) {
    if (_externalListeners[event] == null) {
      _externalListeners[event] = [];
    }
    if (!_externalListeners[event]!.contains(handler)) {
      _externalListeners[event]!.add(handler);
    }
    socket?.on(event, handler);
  }

  void off(String event, [Function(dynamic)? handler]) {
    if (handler != null) {
      _externalListeners[event]?.remove(handler);
      socket?.off(event, handler);
    } else {
      _externalListeners.remove(event);
      socket?.off(event);
    }
  }

  // Room methods remain the same...
  void getAllRooms({
    int limit = 25,
    int page = 1,
    String sort = "DESC",
    String? orderBy,
    String? search,
  }) {
    sendRoomCommand("Index", {
      "Limit": limit,
      "Page": page,
      "Sort": sort,
      "OrderBy": orderBy ?? "RoomId",
      if (search != null) "Search": search,
      "SearchBy": "UserName",
      "Op": "like",
    });
  }

  void roomJoin(int roomId) {
    sendRoomCommand("Join", {"RoomId": roomId});
  }

  void roomLeave(int roomId) {
    sendRoomCommand("Leave", {"RoomId": roomId});
  }

  void roomShow(int roomId) {
    sendRoomCommand("Show", {"RoomId": roomId});
  }

  void roomFavorite(int roomId) {
    sendRoomCommand("Favorite", {"RoomId": roomId});
  }

  void roomTyping({required int roomId, required bool isTyping}) {
    sendRoomCommand(
      "Typing",
      {},
      body: {"RoomId": roomId, "IsTyping": isTyping},
    );
  }

  void getUnreadSummary() {
    sendRoomCommand("UnreadSummary", {});
  }

  void messageIndex({
    required int roomId,
    int limit = 10000,
    int page = 1,
    String sort = "DESC",
    String? orderBy,
    String? search,
  }) async {
    await ensureConnection();
    socket!.emit("Message", {
      "command": "Index",
      "query": {
        "Limit": limit,
        "Page": page,
        "Sort": sort,
        "OrderBy": orderBy ?? "",
        "SearchBy": "",
        "To": "",
        "Search": search ?? "",
        "Op": "",
        "RoomId": roomId,
      },
    });
  }

  void messageDelete({required List<int> messageIds}) async {
    await ensureConnection();
    socket!.emit("Message", {
      "command": "Delete",
      "body": {"Messages": messageIds},
    });
  }

  void messageRead({required int roomId, bool isAll = true, int? messageId}) {
    sendMessageCommand(
      command: "Read",
      query: {
        "RoomId": roomId,
        "IsAll": isAll,
        if (!isAll && messageId != null) "MessageId": messageId,
      },
    );
  }

  void messageTogglePin({required int messageId, required int roomId}) {
    sendMessageCommand(
      command: "Pin",
      body: {"MessageId": messageId, "RoomId": roomId},
    );
  }

  void messageMergeChunk({
    required String uploadId,
    required String totalChunks,
    required String fileName,
    required String tempId,
    required int roomId,
  }) {
    sendMessageCommand(
      command: "MergeChunk",
      body: {
        "UploadId": uploadId,
        "TotalChunks": totalChunks,
        "FileName": fileName,
        "TempId": tempId,
        "RoomId": roomId,
      },
    );
  }

  void messageGetAllPinned({required int roomId}) {
    sendMessageCommand(command: "Favorite", query: {"RoomId": roomId});
  }

  void messageCreate({
    required String type,
    required int roomId,
    String? content,
    String? replyId,
    String? tempId,
    int? totalFiles,
  }) {
    sendMessageCommand(
      command: "Create",
      body: {
        "Content": content,
        "RoomId": roomId,
        "ReplyId": replyId,
        "TempId": tempId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        "TotalFiles": totalFiles,
        "Type": type,
      },
    );
  }

  void createFileMessage({
    required int roomId,
    required String tempId,
    required int totalFiles,
    String? replyId,
  }) {
    messageCreate(
      type: "File",
      roomId: roomId,
      content: "",
      replyId: replyId,
      tempId: tempId,
      totalFiles: totalFiles,
    );
  }

  void createTextMessage({
    required int roomId,
    required String content,
    String? replyId,
  }) {
    messageCreate(
      type: "Text",
      roomId: roomId,
      content: content,
      replyId: replyId,
      totalFiles: 0,
    );
  }

  void createMixedMessage({
    required int roomId,
    required String content,
    required String tempId,
    required int totalFiles,
    String? replyId,
  }) {
    messageCreate(
      type: "Mixed",
      roomId: roomId,
      content: content,
      replyId: replyId,
      tempId: tempId,
      totalFiles: totalFiles,
    );
  }

  void createRoom({
    required String name,
    required List<int> users,
    required List<int> customers,
  }) {
    sendRoomCommand(
      "Create",
      {},
      body: {"Name": name, "Users": users, "Customers": customers},
    );
  }

  void updateRoom({
    required int roomId,
    required String name,
    required List<int> users,
    required List<int> customers,
  }) {
    sendRoomCommand(
      "Update",
      {"RoomId": roomId},
      body: {"Name": name, "Users": users, "Customers": customers},
    );
  }

  void deleteRoom({required int roomId}) {
    sendRoomCommand("Delete", {"RoomId": roomId});
  }

  void getOrCreateRoom({
    required String currentName,
    required String otherName,
    required int currentUserId,
    required int otherMemberId,
  }) {
    sendRoomCommand(
      "GetOrCreate",
      {},
      body: {
        "CurrentUser": {
          "Id": currentUserId,
          "Type": "User",
          "Name": currentName,
        },
        "OtherMember": {"Id": otherMemberId, "Type": "User", "Name": otherName},
      },
    );
  }
}
