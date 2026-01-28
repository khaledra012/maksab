class CreateFolderParams {
  final String folderName;
  final int contractId;
  final int? parentId;

  CreateFolderParams({
    required this.folderName,
    required this.contractId,
    required this.parentId,
  });

  Map<String, dynamic> toQuery() => {
    "FolderName": folderName,
    "ContractId": contractId,
    "ParentId": parentId,
  };
}
