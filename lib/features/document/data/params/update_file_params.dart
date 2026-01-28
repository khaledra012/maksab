class UpdateFileParams {
  final int id;
  final String folderName;

  UpdateFileParams({required this.id, required this.folderName});
  Map<String, dynamic> toQuery() => {"FileName": folderName};
}
