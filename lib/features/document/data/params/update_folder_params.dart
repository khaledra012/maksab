class UpdateFolderParams {
  final int id;
  final String folderName;

  UpdateFolderParams({required this.id, required this.folderName});
  Map<String, dynamic> toQuery() => {"FolderName": folderName};
}
