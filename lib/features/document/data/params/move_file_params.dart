class MoveFileParams {
  final int fileId;
  final int folderId;

  MoveFileParams({required this.folderId, required this.fileId});
  Map<String, dynamic> toQuery() => {"FileId": fileId, "FolderId": folderId};
}
