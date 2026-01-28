class MergeChunksParams {
  final int id;
  final String source;
  final int? folderId;
  final String? uploadType;
  final int totalChunks;
  final bool isLast;
  final String fileName;
  final String uploadId;
  final String tempId;

  MergeChunksParams({
    required this.id,
    required this.source,
    required this.folderId,
    required this.uploadType,
    required this.totalChunks,
    required this.isLast,
    required this.fileName,
    required this.uploadId,
    required this.tempId,
  });

  Map<String, dynamic> toBody() => {
    "Id": id,
    "Source": null,
    "FolderId": folderId,
    "UploadType": uploadType,
    "TotalChunks": totalChunks,
    "IsLast": isLast,
    "FileName": fileName,
    "UploadId": uploadId,
    "TempId": tempId,
  };
}
