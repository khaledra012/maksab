class ShowFolderParams {
  final int folderId;
  final int contractId;

  ShowFolderParams({required this.folderId, required this.contractId});

  Map<String, dynamic> toQuery() => {"Id": folderId};
}
