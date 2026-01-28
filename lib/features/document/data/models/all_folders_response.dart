class AllFoldersResponse {
  AllFoldersResponse({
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
  final int code;
  final AllDocumentsData data;

  factory AllFoldersResponse.fromJson(Map<String, dynamic> json) {
    return AllFoldersResponse(
      message: json["message"] ?? '',
      error: json["error"] ?? false,
      status: json["status"] ?? '',
      command: json["command"] ?? '',
      code: json["code"] ?? 0,
      data: AllDocumentsData.fromJson(json["data"] ?? {}),
    );
  }
}

class AllDocumentsData {
  AllDocumentsData({required this.folders, required this.files});

  final List<FolderData> folders;
  final List<FileData> files;

  factory AllDocumentsData.fromJson(Map<String, dynamic> json) {
    return AllDocumentsData(
      folders:
          json["results"] == null
              ? []
              : (json["results"] as List?)
                      ?.map(
                        (x) => FolderData.fromJson(x as Map<String, dynamic>),
                      )
                      .toList() ??
                  [],
      files:
          json["Files"] == null
              ? []
              : (json["Files"] as List?)
                      ?.map((x) => FileData.fromJson(x as Map<String, dynamic>))
                      .toList() ??
                  [],
    );
  }
}

class FolderData {
  FolderData({
    required this.folderId,
    required this.folderName,
    required this.isEditable,
    required this.folderCreatedAt,
    required this.folderUpdatedAt,
    this.parentFolderId,
  });

  final int folderId;
  final String folderName;
  final bool isEditable;
  final DateTime folderCreatedAt;
  final DateTime folderUpdatedAt;
  final int? parentFolderId;

  factory FolderData.fromJson(Map<String, dynamic> json) {
    return FolderData(
      folderId: json["FolderId"] ?? 0,
      folderName: json["FolderName"] ?? '',
      isEditable: json["IsEditable"] ?? false,
      folderCreatedAt:
          json["FolderCreatedAt"] != null
              ? DateTime.tryParse(json["FolderCreatedAt"].toString()) ??
                  DateTime.now()
              : DateTime.now(),
      folderUpdatedAt:
          json["FolderUpdatedAt"] != null
              ? DateTime.tryParse(json["FolderUpdatedAt"].toString()) ??
                  DateTime.now()
              : DateTime.now(),
      parentFolderId: json["ParentFolderId"] ?? json["ParentId"],
    );
  }

  FolderData copyWith({
    int? folderId,
    String? folderName,
    bool? isEditable,
    DateTime? folderCreatedAt,
    DateTime? folderUpdatedAt,
    int? parentFolderId,
  }) {
    return FolderData(
      folderId: folderId ?? this.folderId,
      folderName: folderName ?? this.folderName,
      isEditable: isEditable ?? this.isEditable,
      folderCreatedAt: folderCreatedAt ?? this.folderCreatedAt,
      folderUpdatedAt: folderUpdatedAt ?? this.folderUpdatedAt,
      parentFolderId: parentFolderId ?? this.parentFolderId,
    );
  }
}

class FileData {
  FileData({
    required this.fileId,
    required this.originalName,
    required this.fileType,
    required this.fileSize,
    required this.fileCreatedAt,
    required this.fileUpdatedAt,
  });

  final int fileId;
  final String originalName;
  final String fileType;
  final int fileSize;
  final DateTime fileCreatedAt;
  final DateTime fileUpdatedAt;

  factory FileData.fromJson(Map<String, dynamic> json) {
    return FileData(
      fileId: json["FileId"] ?? 0,
      originalName: json["OriginalName"] ?? '',
      fileType: json["FileType"] ?? '',
      fileSize: json["FileSize"] ?? 0,
      fileCreatedAt:
          json["FileCreatedAt"] != null
              ? DateTime.tryParse(json["FileCreatedAt"].toString()) ??
                  DateTime.now()
              : DateTime.now(),
      fileUpdatedAt:
          json["FileUpdatedAt"] != null
              ? DateTime.tryParse(json["FileUpdatedAt"].toString()) ??
                  DateTime.now()
              : DateTime.now(),
    );
  }
}
