import 'package:tadween/core/enums/file_action.dart';

class ShowFolderFiles {
  final int id;
  final FileAction type;

  ShowFolderFiles({required this.id, required this.type});

  Map<String, dynamic> toQuery() => {"Type": type.toServerString()};
}
