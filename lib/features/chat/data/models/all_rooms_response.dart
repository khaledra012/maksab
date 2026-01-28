import 'package:tadween/core/entities/pagination_meta.dart';
import 'package:tadween/core/enums/user_status.dart';

class AllRoomsResponse {
  AllRoomsResponse({
    required this.message,
    required this.error,
    required this.status,
    required this.command,
    required this.code,
    required this.data,
  });

  final String message;
  final bool error;
  final String status;
  final String command;
  final num code;
  final AllRoomsData data;

  factory AllRoomsResponse.fromJson(Map<String, dynamic> json) {
    return AllRoomsResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      data: AllRoomsData.fromJson(json["data"]),
    );
  }
}

class AllRoomsData {
  AllRoomsData({required this.meta, required this.results});

  final PaginationMeta meta;
  final List<Result> results;

  factory AllRoomsData.fromJson(Map<String, dynamic> json) {
    return AllRoomsData(
      meta: PaginationMeta.fromJson(json["meta"] ?? {}),
      results:
          json["results"] == null
              ? []
              : List<Result>.from(
                json["results"]!.map((x) => Result.fromJson(x)),
              ),
    );
  }
}

class Result {
  Result({
    required this.roomId,
    required this.roomName,
    required this.roomType,
    required this.roomCreatedAt,
    required this.roomCreator,
    required this.roomUsers,
    required this.roomCustomers,
    required this.lastMessage,
    required this.roomIsFavorite,
    this.typingUsers,
    this.unreadCount,
  });

  final num roomId;
  final String roomName;
  final String? roomType;
  final DateTime? roomCreatedAt;
  final Room? roomCreator;
  final List<Room> roomUsers;
  final List<RoomCustomer> roomCustomers;
  final LastMessage? lastMessage;
  final bool? roomIsFavorite;
  final List<String>? typingUsers;
  final int? unreadCount;

  factory Result.fromJson(Map<String, dynamic> json) {
    return Result(
      roomId: json["RoomId"],
      roomName: json["RoomName"],
      roomType: json["RoomType"],
      roomCreatedAt: DateTime.tryParse(json["RoomCreatedAt"] ?? ""),
      roomCreator:
          json["RoomCreator"] == null
              ? null
              : Room.fromJson(json["RoomCreator"]),
      roomUsers:
          json["RoomUsers"] == null
              ? []
              : List<Room>.from(
                json["RoomUsers"]!.map((x) => Room.fromJson(x)),
              ),
      roomCustomers:
          json["RoomCustomers"] == null
              ? []
              : List<RoomCustomer>.from(
                json["RoomCustomers"]!.map((x) => RoomCustomer.fromJson(x)),
              ),
      lastMessage:
          json["LastMessage"] == null
              ? null
              : LastMessage.fromJson(json["LastMessage"]),
      roomIsFavorite: json["RoomIsFavorite"],
      typingUsers: [],
      unreadCount: json["UnreadCount"],
    );
  }

  Result copyWith({
    num? roomId,
    String? roomName,
    String? roomType,
    DateTime? roomCreatedAt,
    Room? roomCreator,
    List<Room>? roomUsers,
    List<RoomCustomer>? roomCustomers,
    LastMessage? lastMessage,
    bool? roomIsFavorite,
    bool? isPinned,
    List<String>? typingUsers,
    int? unreadCount,
  }) {
    return Result(
      roomId: roomId ?? this.roomId,
      roomName: roomName ?? this.roomName,
      roomType: roomType ?? this.roomType,
      roomCreatedAt: roomCreatedAt ?? this.roomCreatedAt,
      roomCreator: roomCreator ?? this.roomCreator,
      roomUsers: roomUsers ?? this.roomUsers,
      roomCustomers: roomCustomers ?? this.roomCustomers,
      lastMessage: lastMessage ?? this.lastMessage,
      roomIsFavorite: roomIsFavorite ?? this.roomIsFavorite,
      typingUsers: typingUsers ?? this.typingUsers,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}

class LastMessage {
  LastMessage({
    required this.messageContent,
    required this.messageCreatedAt,
    this.messageFiles,
  });

  final String? messageContent;
  final DateTime? messageCreatedAt;
  final List<dynamic>? messageFiles;

  // Helper function to clean message content from special characters
  static String? _cleanMessageContent(String? content) {
    if (content == null) return null;
    // Replace various space representations with normal space
    return content
        .replaceAll('\u2423', ' ') // ␣ OPEN BOX
        .replaceAll('\u00A0', ' ') // Non-breaking space
        .replaceAll('\u202F', ' ') // Narrow no-break space
        .replaceAll('\u2007', ' ') // Figure space
        .trim();
  }

  factory LastMessage.fromJson(Map<String, dynamic> json) {
    return LastMessage(
      messageContent: _cleanMessageContent(json["MessageContent"] ?? ""),
      messageCreatedAt: DateTime.tryParse(json["MessageCreatedAt"] ?? ""),
      messageFiles: json["MessageFiles"] as List<dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => {
    "MessageContent": messageContent,
    "MessageCreatedAt": messageCreatedAt?.toIso8601String(),
    "MessageFiles": messageFiles,
  };

  @override
  String toString() {
    return "$messageContent, $messageCreatedAt, ";
  }
}

class Room {
  Room({
    required this.userId,
    required this.userName,
    required this.userOnlineStatus,
  });

  final num? userId;
  final String? userName;
  final UserStatusType userOnlineStatus;

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      userId: json["UserId"],
      userName: json["UserName"],
      userOnlineStatus: UserStatusType.fromString(json["UserOnlineStatus"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "UserId": userId,
    "UserName": userName,
    "UserOnlineStatus": userOnlineStatus,
  };

  @override
  String toString() {
    return "$userId, $userName, $userOnlineStatus, ";
  }
}

class RoomCustomer {
  RoomCustomer({
    required this.customerId,
    required this.customerName,
    required this.customerOnlineStatus,
  });

  final num customerId;
  final String customerName;
  final UserStatusType customerOnlineStatus;

  factory RoomCustomer.fromJson(Map<String, dynamic> json) {
    return RoomCustomer(
      customerId: json["CustomerId"],
      customerName: json["CustomerName"],
      customerOnlineStatus: UserStatusType.fromString(
        json["CustomerOnlineStatus"],
      ),
    );
  }
}
