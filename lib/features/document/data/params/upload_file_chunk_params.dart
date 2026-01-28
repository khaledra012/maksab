import 'dart:io';
import 'package:dio/dio.dart';

class UploadFileChunkParams {
  final bool isLast;
  final File chunk;
  final int uploadId;
  final int chunkIndex;
  final String tempId;

  UploadFileChunkParams({
    required this.isLast,
    required this.chunk,
    required this.uploadId,
    required this.chunkIndex,
    required this.tempId,
  });
  Map<String, dynamic> toQuery() => {
    "UploadId": uploadId,
    "ChunkIndex": chunkIndex,
    "TempId": tempId,
  };

  Map<String, dynamic> toBody() => {
    "IsLast": isLast,
    "chunk": MultipartFile.fromFileSync(chunk.path),
  };
}
