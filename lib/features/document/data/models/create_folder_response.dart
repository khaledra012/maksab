import 'package:tadween/features/document/data/models/all_folders_response.dart';

class CreateFolderResponse {
  CreateFolderResponse({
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
  final FolderData data;

  factory CreateFolderResponse.fromJson(Map<String, dynamic> json) {
    return CreateFolderResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      data: FolderData.fromJson(json["data"]),
    );
  }
}
