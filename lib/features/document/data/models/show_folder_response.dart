import 'package:tadween/features/document/data/models/all_folders_response.dart';

class ShowFolderResponse {
  ShowFolderResponse({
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
  final Data data;

  factory ShowFolderResponse.fromJson(Map<String, dynamic> json) {
    return ShowFolderResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      data: Data.fromJson(json["data"]),
    );
  }
}

class Data {
  Data({required this.folders, required this.files});

  final List<FolderData> folders;
  final List<FileData> files;

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      folders:
          json["Folders"] == null
              ? []
              : List<FolderData>.from(
                json["Folders"]!.map((x) => FolderData.fromJson(x)),
              ),
      files:
          json["Files"] == null
              ? []
              : List<FileData>.from(
                json["Files"]!.map((x) => FileData.fromJson(x)),
              ),
    );
  }
}
