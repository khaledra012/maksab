import 'package:tadween/core/enums/file_type.dart';

class FilesResponse {
  FilesResponse({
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
  final num? code;
  final List<FileData> data;

  factory FilesResponse.fromJson(Map<String, dynamic> json) {
    return FilesResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      data:
          json["data"] == null
              ? []
              : List<FileData>.from(
                json["data"]!.map((x) => FileData.fromJson(x)),
              ),
    );
  }
}

class FileData {
  FileData({
    required this.fileId,
    required this.originalName,
    required this.fileMimeType,
    required this.fileType,
    required this.fileUploadType,
  });

  final int fileId;
  final String originalName;
  final String fileMimeType;
  final FileType fileType;
  final String fileUploadType;

  factory FileData.fromJson(Map<String, dynamic> json) {
    return FileData(
      fileId: json["FileId"],
      originalName: json["OriginalName"],
      fileMimeType: json["FileMimeType"],
      fileType: FileType.fromString(json["FileType"]),
      fileUploadType: json["FileUploadType"],
    );
  }
}
