import 'package:tadween/core/enums/file_type.dart';

class ReadFileResponse {
  ReadFileResponse({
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
  final ReadFileData data;

  factory ReadFileResponse.fromJson(Map<String, dynamic> json) {
    return ReadFileResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      data: ReadFileData.fromJson(json["data"]),
    );
  }
}

class ReadFileData {
  ReadFileData({
    required this.fileId,
    required this.fileName,
    required this.originalName,
    required this.filePath,
    required this.fileMimeType,
    required this.fileType,
    required this.fileUploadType,
  });

  final num? fileId;
  final String? fileName;
  final String? originalName;
  final String filePath;
  final String? fileMimeType;
  final FileType fileType;
  final String? fileUploadType;

  factory ReadFileData.fromJson(Map<String, dynamic> json) {
    return ReadFileData(
      fileId: json["FileId"],
      fileName: json["FileName"],
      originalName: json["OriginalName"],
      filePath: json["FilePath"],
      fileMimeType: json["FileMimeType"],
      fileType: FileType.fromString(json["FileType"]),
      fileUploadType: json["FileUploadType"],
    );
  }
}
