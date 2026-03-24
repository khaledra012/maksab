part of '../document_cubit.dart';

extension FileOperations on DocumentCubit {
  /// Updates a file's name.
  Future<void> updateFile({
    required int fileId,
    required String fileName,
  }) async {
    emitState(DocumentFileUpdating());

    final params = UpdateFileParams(id: fileId, folderName: fileName);

    final result = await repository.updateFile(params);
    result.fold((failure) => emitState(DocumentError(failure.message)), (_) {
      // Refresh the current folder view to show the updated file name
      if (_selectedFolder != null) {
        selectFolder(_selectedFolder!);
      } else {
        loadAllFolders();
      }
    });
  }

  /// Deletes a file.
  Future<void> deleteFile(int fileId) async {
    final result = await repository.deleteFile(fileId);
    result.fold((failure) => emitState(DocumentError(failure.message)), (_) {
      final currentState = state;
      if (currentState is DocumentFoldersLoaded) {
        final updatedFiles =
            currentState.currentFolderFiles
                .where((f) => f.fileId != fileId)
                .toList();
        emitState(currentState.copyWith(currentFolderFiles: updatedFiles));
      }
    });
  }

  /// Moves a file to a different folder.
  Future<void> moveFile({
    required int fileId,
    required int targetFolderId,
  }) async {
    emitState(DocumentFileMoving());

    final params = MoveFileParams(fileId: fileId, folderId: targetFolderId);

    final result = await repository.moveFile(params);
    result.fold((failure) => emitState(DocumentError(failure.message)), (_) {
      // Refresh the current view
      if (_selectedFolder != null) {
        selectFolder(_selectedFolder!);
      } else {
        // If viewing root, refresh root view
        loadAllFolders();
      }
    });
  }
}
