import 'package:tadween/features/document/data/models/all_folders_response.dart';

class FileOrFolder {
  final bool isFolder;
  final FileData? file;
  final FolderData? folder;

  FileOrFolder({required this.isFolder, this.folder, this.file});
}
