import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tadween/features/document/data/params/merge_chunks_params.dart';
import 'package:tadween/features/document/data/params/upload_file_chunk_params.dart';
import 'package:tadween/features/document/data/repositories/document_repository.dart';

@injectable
class ChunkedUploadService {
  static const int chunkSize = 1024 * 1024; // 1MB chunks

  Future<void> uploadFile({
    required File file,
    required int? folderId,
    required int contractId,
    required Function(double progress, int uploadedChunks, int totalChunks)
    onProgress,
    required DocumentRepository repository,
  }) async {
    final fileSize = await file.length();
    final totalChunks = (fileSize / chunkSize).ceil();
    final fileName = file.path.split('/').last;
    final uploadId = _generateUploadId(fileName);
    final tempId = _generateTempId();

    // Create temporary directory for chunks
    final tempDir = await getTemporaryDirectory();
    final chunksDir = Directory('${tempDir.path}/chunks_$tempId');
    await chunksDir.create(recursive: true);

    try {
      // Split file into chunks
      final chunks = <File>[];
      final fileStream = file.openRead();
      int chunkIndex = 0;
      List<int> buffer = [];

      await for (final data in fileStream) {
        buffer.addAll(data);

        while (buffer.length >= chunkSize) {
          final chunkData = buffer.sublist(0, chunkSize);
          buffer = buffer.sublist(chunkSize);

          final chunkFile = File('${chunksDir.path}/chunk_$chunkIndex');
          await chunkFile.writeAsBytes(chunkData);
          chunks.add(chunkFile);
          chunkIndex++;
        }
      }

      // Write remaining data as last chunk
      if (buffer.isNotEmpty) {
        final chunkFile = File('${chunksDir.path}/chunk_$chunkIndex');
        await chunkFile.writeAsBytes(buffer);
        chunks.add(chunkFile);
        chunkIndex++;
      }

      // Upload each chunk
      int uploadedChunks = 0;
      for (int i = 0; i < chunks.length; i++) {
        final isLast = i == chunks.length - 1;

        final uploadParams = UploadFileChunkParams(
          isLast: isLast,
          chunk: chunks[i],
          uploadId: uploadId,
          chunkIndex: i,
          tempId: tempId,
        );

        final result = await repository.uploadFileChunk(uploadParams);
        result.fold((failure) => throw Exception(failure.message), (_) {
          uploadedChunks++;
          final progress = uploadedChunks / totalChunks;
          onProgress(progress, uploadedChunks, totalChunks);
        });
      }
      final mergeParams = MergeChunksParams(
        id: contractId,
        source: '',
        folderId: folderId,
        uploadType: 'Folder',
        totalChunks: totalChunks,
        isLast: true,
        fileName: fileName,
        uploadId: uploadId.toString(),
        tempId: tempId,
      );
      final mergeResult = await repository.mergeChunks(mergeParams);
      mergeResult.fold((failure) => throw Exception(failure.message), (_) {});
    } finally {
      if (await chunksDir.exists()) {
        await chunksDir.delete(recursive: true);
      }
    }
  }

  int _generateUploadId(String fileName) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '$fileName-$timestamp'.hashCode;
  }

  String _generateTempId() {
    final random = DateTime.now().millisecondsSinceEpoch.toString();
    final bytes = utf8.encode(random);
    final digest = md5.convert(bytes);
    return digest.toString();
  }
}
