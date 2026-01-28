class MoveFolderParams {
  final int folderId;
  final int parentId;

  MoveFolderParams({required this.folderId, required this.parentId});
  Map<String, dynamic> toQuery() => {
    "ParentId": parentId,
    "FolderId": folderId,
  };
}
