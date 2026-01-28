import 'package:tadween/core/enums/file_type.dart';
import 'package:tadween/core/entities/pagination_meta.dart';

class ReadChatFileResponse {
  ReadChatFileResponse({
    required this.message,
    required this.error,
    required this.status,
    required this.command,
    required this.code,
    required this.data,
  });

  final String? message;
  final bool? error;
  final String? status;
  final String? command;
  final num code;
  final ReadChatFileData data;

  factory ReadChatFileResponse.fromJson(Map<String, dynamic> json) {
    return ReadChatFileResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      data: ReadChatFileData.fromJson(json["data"] ?? {}),
    );
  }
}

class ReadChatFileData {
  ReadChatFileData({
    required this.fileId,
    required this.fileName,
    required this.originalName,
    required this.filePath,
    required this.fileMimeType,
    required this.fileType,
    required this.fileUploadType,
    required this.meta,
    required this.content,
  });

  final num? fileId;
  final String? fileName;
  final String? originalName;
  final String filePath;
  final String? fileMimeType;
  final FileType fileType;
  final String? fileUploadType;
  final PaginationMeta meta;
  final List<String> content;

  factory ReadChatFileData.fromJson(Map<String, dynamic> json) {
    return ReadChatFileData(
      fileId: json["FileId"],
      fileName: json["FileName"],
      originalName: json["OriginalName"],
      filePath: json["FilePath"] ?? '',
      fileMimeType: json["FileMimeType"],
      fileType: FileType.fromString(json["FileType"] ?? ''),
      fileUploadType: json["FileUploadType"],
      meta: PaginationMeta.fromJson(json["meta"] ?? {}),
      content:
          json["content"] == null ? [] : List<String>.from(json["content"]),
    );
  }
}
