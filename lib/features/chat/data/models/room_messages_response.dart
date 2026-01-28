import 'package:tadween/core/entities/pagination_meta.dart';

class RoomMessagesResponse {
  RoomMessagesResponse({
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
  final RoomMessagesData data;

  factory RoomMessagesResponse.fromJson(Map<String, dynamic> json) {
    return RoomMessagesResponse(
      message: json["message"] ?? '',
      error: json["error"] ?? false,
      status: json["status"] ?? '',
      command: json["command"] ?? '',
      code: json["code"] ?? 0,
      data: RoomMessagesData.fromJson(json["data"] ?? {}),
    );
  }
}

class RoomMessagesData {
  RoomMessagesData({required this.meta, required this.results});

  final PaginationMeta meta;
  final List<MessageResult> results;

  factory RoomMessagesData.fromJson(Map<String, dynamic> json) {
    return RoomMessagesData(
      meta: PaginationMeta.fromJson(json["meta"] ?? {}),
      results:
          json["results"] == null
              ? []
              : List<MessageResult>.from(
                json["results"]!.map((x) => MessageResult.fromJson(x)),
              ),
    );
  }
}

class MessageResult {
  MessageResult({
    required this.messageId,
    required this.roomId,
    required this.messageContent,
    required this.messageCreatedAt,
    required this.messageSender,
    required this.messageFiles,
    required this.messageReply,
    required this.seenBy,
    this.isPinned,
    this.isDeleted,
    this.isUploading = false,
    this.uploadProgress = 0.0,
  });

  final num messageId;
  final num? roomId;
  final String? messageContent;
  final DateTime? messageCreatedAt;
  final MessageSender? messageSender;
  final List<MessageFile> messageFiles;
  final MessageReply? messageReply;
  final List<MessageSeenBy> seenBy;

  final bool? isPinned;
  final bool? isDeleted;
  final bool isUploading;
  final double uploadProgress;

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

  factory MessageResult.fromJson(Map<String, dynamic> json) {
    // Check if message is deleted
    final isDeleted = json["IsDeleted"] == true;

    // Handle message content - if deleted, show deleted message text
    String? content;
    if (isDeleted) {
      content = "This message has been deleted.";
    } else {
      content = _cleanMessageContent(json["MessageContent"] ?? json["Content"]);
    }

    // Check if message is pinned - Pin can be null or an object
    final pinData = json["Pin"];
    final isPinned = pinData != null && pinData is Map<String, dynamic>;
    final seenByList =
        json["SeenBy"] != null
            ? List<MessageSeenBy>.from(
              json["SeenBy"].map((x) => MessageSeenBy.fromJson(x)),
            )
            : <MessageSeenBy>[];
    return MessageResult(
      messageId: json["MessageId"] ?? 0,
      roomId: json["RoomId"],
      messageContent: content,
      seenBy: seenByList,

      messageCreatedAt:
          json["MessageCreatedAt"] != null
              ? DateTime.tryParse(json["MessageCreatedAt"])
              : json["CreatedAt"] != null
              ? DateTime.tryParse(json["CreatedAt"])
              : null,
      messageSender:
          json["MessageSender"] != null
              ? MessageSender.fromJson(json["MessageSender"])
              : json["Sender"] != null
              ? MessageSender.fromJson(json["Sender"])
              : null,
      messageFiles:
          json["MessageFiles"] != null
              ? List<MessageFile>.from(
                json["MessageFiles"]!.map((x) => MessageFile.fromJson(x)),
              )
              : json["Files"] != null
              ? List<MessageFile>.from(
                json["Files"]!.map((x) => MessageFile.fromJson(x)),
              )
              : [],
      messageReply:
          json["MessageReply"] != null
              ? MessageReply.fromJson(json["MessageReply"])
              : json["ReplyTo"] != null
              ? MessageReply.fromJson(json["ReplyTo"])
              : json["Reply"] != null
              ? MessageReply.fromJson(json["Reply"])
              : null,
      isPinned: json["IsPinned"] ?? isPinned ?? false,
      isDeleted: isDeleted,
    );
  }

  MessageResult copyWith({
    num? messageId,
    num? roomId,
    String? messageContent,
    DateTime? messageCreatedAt,
    MessageSender? messageSender,
    List<MessageFile>? messageFiles,
    MessageReply? messageReply,
    bool? isPinned,
    bool? isDeleted,
    List<MessageSeenBy>? seenBy,
    bool? isUploading,
    double? uploadProgress,
  }) {
    return MessageResult(
      messageId: messageId ?? this.messageId,
      roomId: roomId ?? this.roomId,
      messageContent: messageContent ?? this.messageContent,
      messageCreatedAt: messageCreatedAt ?? this.messageCreatedAt,
      messageSender: messageSender ?? this.messageSender,
      messageFiles: messageFiles ?? this.messageFiles,
      messageReply: messageReply ?? this.messageReply,
      isPinned: isPinned ?? this.isPinned,
      isDeleted: isDeleted ?? this.isDeleted,
      seenBy: seenBy ?? this.seenBy,
      isUploading: isUploading ?? this.isUploading,
      uploadProgress: uploadProgress ?? this.uploadProgress,
    );
  }
}

class MessageSender {
  MessageSender({
    required this.userId,
    required this.userName,
    required this.userAvatar,
  });

  final num userId;
  final String? userName;
  final String? userAvatar;

  factory MessageSender.fromJson(Map<String, dynamic> json) {
    return MessageSender(
      userId: json["UserId"] ?? json["Id"],
      userName: json["UserName"] ?? json["Name"] ?? '',
      userAvatar: json["UserAvatar"],
    );
  }
}

class MessageFile {
  MessageFile({
    required this.fileId,
    required this.fileName,
    required this.originalName,
    required this.filePath,
    required this.fileType,
  });

  final num fileId;
  final String? fileName;
  final String? originalName;
  final String? filePath;
  final String? fileType;

  factory MessageFile.fromJson(Map<String, dynamic> json) {
    // Handle FileType - can be from FileType or FileMimeType
    String? fileType = json["FileType"];
    if (fileType == null || fileType.isEmpty) {
      // Try to extract from FileMimeType (e.g., "image/png" -> "png")
      final mimeType = json["FileMimeType"] as String?;
      if (mimeType != null && mimeType.isNotEmpty) {
        final parts = mimeType.split('/');
        if (parts.length > 1) {
          fileType = parts[1]; // Get extension from mime type
        }
      }
    }

    return MessageFile(
      fileId: json["FileId"],
      fileName: json["FileName"],
      originalName: json["OriginalName"],
      filePath: json["FilePath"],
      fileType: fileType,
    );
  }
}

class MessageReply {
  MessageReply({
    required this.replyId,
    required this.replyContent,
    required this.replySenderName,
  });

  final num replyId;
  final String? replyContent;
  final String? replySenderName;

  factory MessageReply.fromJson(Map<String, dynamic> json) {
    // Handle ReplyTo structure which has Sender object
    String? senderName;
    if (json["Sender"] != null && json["Sender"] is Map<String, dynamic>) {
      final sender = json["Sender"] as Map<String, dynamic>;
      senderName = sender["Name"] ?? sender["UserName"];
    } else {
      senderName = json["ReplySenderName"] ?? json["SenderName"];
    }

    return MessageReply(
      replyId: json["ReplyId"] ?? json["MessageId"] ?? json["Id"] ?? 0,
      replyContent: MessageResult._cleanMessageContent(
        json["ReplyContent"] ?? json["Content"],
      ),
      replySenderName: senderName,
    );
  }
}

class MessageSeenBy {
  MessageSeenBy({required this.seenAt, this.user, this.customer});

  final DateTime? seenAt;
  final SeenUser? user;
  final SeenCustomer? customer;

  factory MessageSeenBy.fromJson(Map<String, dynamic> json) {
    return MessageSeenBy(
      seenAt: json["SeenAt"] != null ? DateTime.tryParse(json["SeenAt"]) : null,
      user: json["User"] != null ? SeenUser.fromJson(json["User"]) : null,
      customer:
          json["Customer"] != null
              ? SeenCustomer.fromJson(json["Customer"])
              : null,
    );
  }

  /// Helper: name to show in UI
  String get displayName {
    if (user != null) return user!.name ?? '';
    if (customer != null) return customer!.name ?? '';
    return '';
  }
}

class SeenUser {
  SeenUser({required this.id, this.name});

  final num id;
  final String? name;

  factory SeenUser.fromJson(Map<String, dynamic> json) {
    return SeenUser(id: json["Id"], name: json["Name"]);
  }
}

class SeenCustomer {
  SeenCustomer({required this.id, this.name});

  final num id;
  final String? name;

  factory SeenCustomer.fromJson(Map<String, dynamic> json) {
    return SeenCustomer(id: json["Id"], name: json["Name"]);
  }
}
