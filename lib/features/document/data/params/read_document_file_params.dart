import 'package:tadween/core/enums/file_action.dart';

class ReadDocumentFileParams {
  final int fileId;
  final FileAction type;
  final String? originalFileName;

  const ReadDocumentFileParams({
    required this.fileId,
    required this.type,
    this.originalFileName,
  });

  Map<String, dynamic> get toParams => {'Type': type.toServerString()};
}
