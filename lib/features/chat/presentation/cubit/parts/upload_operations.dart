part of '../chat_cubit.dart';

extension UploadOperations on ChatCubit {
  Future<void> sendFileMessage({
    required int roomId,
    required String tempId,
    required int totalFiles,
    required List<String> filePaths,
    String? replyId,
  }) async {
    final tempMessageId = -DateTime.now().millisecondsSinceEpoch;
    final tempMessage = MessageResult(
      messageId: tempMessageId,
      roomId: roomId,
      messageContent: null,
      messageCreatedAt: DateTime.now(),
      messageSender: null,
      messageFiles:
          filePaths.map((path) {
            return MessageFile(
              fileId: 0,
              fileName: path.split('/').last,
              originalName: path.split('/').last,
              filePath: path,
              fileType: path.split('.').last,
            );
          }).toList(),
      messageReply: null,
      seenBy: [],
      isUploading: true,
      uploadProgress: 0.0,
    );

    final existingMessages = _roomMessages[roomId] ?? [];
    existingMessages.add(tempMessage);
    _roomMessages[roomId] = existingMessages;

    _emitMessageUpdate(roomId);

    socketService.createFileMessage(
      roomId: roomId,
      tempId: tempId,
      totalFiles: totalFiles,
      replyId: replyId,
    );

    int totalChunksAllFiles = 0;
    int uploadedChunksAllFiles = 0;

    for (final filePath in filePaths) {
      final file = File(filePath);
      final fileSize = await file.length();
      totalChunksAllFiles += (fileSize / (1024 * 1024)).ceil();
    }
    if (totalChunksAllFiles == 0) totalChunksAllFiles = 1;

    for (final filePath in filePaths) {
      await uploadFile(
        File(filePath),
        tempId,
        roomId,
        onChunkUploaded: () {
          uploadedChunksAllFiles++;
          final progress = uploadedChunksAllFiles / totalChunksAllFiles;
          _updateUploadProgress(roomId, tempMessageId, progress);
        },
      );
    }

    _updateUploadProgress(roomId, tempMessageId, 1.0, isUploading: false);
  }

  Future<void> sendMixedMessage({
    required int roomId,
    required String content,
    required String tempId,
    required int totalFiles,
    required List<String> filePaths,
    String? replyId,
  }) async {
    final tempMessageId = -DateTime.now().millisecondsSinceEpoch;
    final tempMessage = MessageResult(
      messageId: tempMessageId,
      roomId: roomId,
      messageContent: content,
      messageCreatedAt: DateTime.now(),
      messageSender: null,
      messageFiles:
          filePaths.map((path) {
            return MessageFile(
              fileId: 0,
              fileName: path.split('/').last,
              originalName: path.split('/').last,
              filePath: path,
              fileType: path.split('.').last,
            );
          }).toList(),
      messageReply: null,
      seenBy: [],
      isUploading: true,
      uploadProgress: 0.0,
    );

    final existingMessages = _roomMessages[roomId] ?? [];
    existingMessages.add(tempMessage);
    _roomMessages[roomId] = existingMessages;

    _emitMessageUpdate(roomId);

    socketService.createMixedMessage(
      roomId: roomId,
      content: content,
      tempId: tempId,
      totalFiles: totalFiles,
      replyId: replyId,
    );

    int totalChunksAllFiles = 0;
    int uploadedChunksAllFiles = 0;

    for (final filePath in filePaths) {
      final file = File(filePath);
      final fileSize = await file.length();
      totalChunksAllFiles += (fileSize / (1024 * 1024)).ceil();
    }
    if (totalChunksAllFiles == 0) totalChunksAllFiles = 1;

    for (final filePath in filePaths) {
      await uploadFile(
        File(filePath),
        tempId,
        roomId,
        onChunkUploaded: () {
          uploadedChunksAllFiles++;
          final progress = uploadedChunksAllFiles / totalChunksAllFiles;
          _updateUploadProgress(roomId, tempMessageId, progress);
        },
      );
    }

    _updateUploadProgress(roomId, tempMessageId, 1.0, isUploading: false);
  }

  Future<void> uploadFile(
    File file,
    String tempId,
    int roomId, {
    void Function()? onChunkUploaded,
  }) async {
    const int chunkSize = 1024 * 1024; // 1MB
    final fileSize = await file.length();
    final totalChunks = (fileSize / chunkSize).ceil();
    final fileName = file.path.split('/').last;
    final uploadId = generateUploadId(fileName);

    final tempDir = await getTemporaryDirectory();
    final chunksDir = Directory('${tempDir.path}/chunks_${uploadId}_$tempId');
    if (!await chunksDir.exists()) {
      await chunksDir.create(recursive: true);
    }

    try {
      final fileStream = file.openRead();
      int chunkIndex = 0;
      List<int> buffer = [];

      await for (final data in fileStream) {
        buffer.addAll(data);

        while (buffer.length >= chunkSize) {
          final chunkData = buffer.sublist(0, chunkSize);
          buffer = buffer.sublist(chunkSize);
          await processAndUploadChunk(
            chunksDir,
            chunkIndex,
            chunkData,
            uploadId,
            tempId,
            totalChunks,
          );
          onChunkUploaded?.call();
          chunkIndex++;
        }
      }

      if (buffer.isNotEmpty) {
        await processAndUploadChunk(
          chunksDir,
          chunkIndex,
          buffer,
          uploadId,
          tempId,
          totalChunks,
          isLast: true,
        );
        onChunkUploaded?.call();
      }

      socketService.messageMergeChunk(
        uploadId: uploadId.toString(),
        totalChunks: totalChunks.toString(),
        fileName: fileName,
        tempId: tempId,
        roomId: roomId,
      );
    } catch (e) {
      log('Error uploading file $fileName: $e');
    } finally {
      if (await chunksDir.exists()) {
        await chunksDir.delete(recursive: true);
      }
    }
  }

  Future<void> processAndUploadChunk(
    Directory chunksDir,
    int chunkIndex,
    List<int> data,
    int uploadId,
    String tempId,
    int totalChunks, {
    bool isLast = false,
  }) async {
    final chunkFile = File('${chunksDir.path}/chunk_$chunkIndex');
    await chunkFile.writeAsBytes(data);

    final params = UploadFileChunkParams(
      isLast: isLast || (chunkIndex == totalChunks - 1),
      chunk: chunkFile,
      uploadId: uploadId,
      chunkIndex: chunkIndex,
      tempId: tempId,
    );

    final result = await documentRepository.uploadFileChunk(params);
    result.fold((l) => throw Exception(l.message), (r) => null);
  }

  int generateUploadId(String fileName) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return '$fileName-$timestamp'.hashCode;
  }
}
