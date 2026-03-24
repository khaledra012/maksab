part of '../document_cubit.dart';

extension UploadOperations on DocumentCubit {
  /// Uploads a file in chunks.
  Future<void> uploadFile({required File file, required int? folderId}) async {
    if (_contractId == null) return;

    final targetFolderId = folderId;

    try {
      await uploadService.uploadFile(
        file: file,
        folderId: targetFolderId,
        contractId: _contractId!,
        onProgress: (progress, uploadedChunks, totalChunks) {
          emitState(
            DocumentUploading(
              fileName: file.path.split('/').last,
              progress: progress,
              uploadedChunks: uploadedChunks,
              totalChunks: totalChunks,
            ),
          );
        },
        repository: repository,
      );

      emitState(DocumentUploadSuccess(file.path.split('/').last));

      // Refresh the folder content to show the newly uploaded file
      if (_selectedFolder != null) {
        await selectFolder(_selectedFolder!);
      } else if (targetFolderId != null && targetFolderId > 0) {
        // If uploading to a specific folder, find and select it
        final folder = _allFolders.firstWhere(
          (f) => f.folderId == targetFolderId,
          orElse:
              () => FolderData(
                folderId: targetFolderId,
                folderName: 'Unknown',
                isEditable: false,
                folderCreatedAt: DateTime.now(),
                folderUpdatedAt: DateTime.now(),
                parentFolderId: null,
              ),
        );
        await selectFolder(folder);
      } else {
        // Refresh root folder
        await loadAllFolders();
      }
    } catch (e) {
      emitState(
        DocumentUploadError(
          fileName: file.path.split('/').last,
          message: e.toString(),
        ),
      );
    }
  }

  /// Clears the upload state and returns to the folder view.
  void clearUploadState() {
    final currentState = state;
    if (currentState is DocumentUploadSuccess ||
        currentState is DocumentUploadError) {
      if (currentState is DocumentFoldersLoaded) {
        emitState(currentState);
      } else {
        emitState(
          DocumentFoldersLoaded(
            folders: _allFolders,
            selectedFolder: _selectedFolder,
            currentFolderFiles: [],
            currentFolderSubfolders: [],
          ),
        );
      }
    }
  }
}
