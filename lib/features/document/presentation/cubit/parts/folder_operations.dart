part of '../document_cubit.dart';

extension FolderOperations on DocumentCubit {
  /// Loads all folders for the current contract.
  Future<void> loadAllFolders() async {
    if (_contractId == null) return;

    emitState(DocumentLoading());
    final params = AllFolderParams(
      contractId: _contractId!,
      name: _folderNameFilter,
      page: 1,
      limit: 100,
    );

    final result = await repository.getAllFolders(params);
    result.fold((failure) => emitState(DocumentError(failure.message)), (
      response,
    ) {
      _updateFolderCache(response.data.folders);

      final subfolders =
          _folderNameFilter != null
              ? _allFolders
              : _allFolders
                  .where(
                    (f) => f.parentFolderId == null || f.parentFolderId == 0,
                  )
                  .toList();

      emitState(
        DocumentFoldersLoaded(
          folders: _allFolders,
          currentFolderFiles: response.data.files,
          currentFolderSubfolders: subfolders,
        ),
      );
    });
  }

  /// Selects a folder and loads its content.
  Future<void> selectFolder(FolderData folder) async {
    if (_contractId == null) return;

    _selectedFolder = folder;
    emitState(DocumentLoading());

    final params = ShowFolderParams(
      folderId: folder.folderId.toInt(),
      contractId: _contractId!,
    );

    final result = await repository.showFolders(params);
    result.fold((failure) => emitState(DocumentError(failure.message)), (
      response,
    ) {
      // Fix: Ensure returned subfolders have the correct parentFolderId
      final fixedSubfolders =
          response.data.folders.map((f) {
            if (f.parentFolderId == null || f.parentFolderId == 0) {
              return f.copyWith(parentFolderId: folder.folderId);
            }
            return f;
          }).toList();

      _updateFolderCache(fixedSubfolders);
      _updateFolderCache([folder]); // Ensure selected folder is in cache

      emitState(
        DocumentFoldersLoaded(
          folders: _allFolders,
          selectedFolder: folder,
          currentFolderFiles: response.data.files,
          currentFolderSubfolders: fixedSubfolders,
        ),
      );
    });
  }

  /// Loads the files and subfolders for a given folder.
  Future<void> loadFolderFiles(int folderId) async {
    if (_contractId == null) return;

    emitState(DocumentLoading());

    final params = ShowFolderFiles(id: folderId, type: FileAction.view);

    final result = await repository.showFolderFiles(params);
    result.fold((failure) => emitState(DocumentError(failure.message)), (
      response,
    ) {
      // Fix: Ensure returned subfolders have the correct parentFolderId
      final fixedSubfolders =
          response.data.folders.map((f) {
            if (f.parentFolderId == null || f.parentFolderId == 0) {
              return f.copyWith(parentFolderId: folderId);
            }
            return f;
          }).toList();

      _updateFolderCache(fixedSubfolders);

      final currentState = state;
      if (currentState is DocumentFoldersLoaded) {
        emitState(
          currentState.copyWith(
            folders: _allFolders,
            currentFolderFiles: response.data.files,
            currentFolderSubfolders: fixedSubfolders,
          ),
        );
      }
    });
  }

  /// Creates a new folder.
  Future<void> createFolder({required String folderName, int? parentId}) async {
    if (_contractId == null) return;

    emitState(DocumentFolderCreating());

    final targetParentId = parentId ?? _selectedFolder?.folderId.toInt();

    final params = CreateFolderParams(
      folderName: folderName,
      contractId: _contractId!,
      parentId: targetParentId,
    );

    final result = await repository.createFolders(params);
    result.fold((failure) => emitState(DocumentError(failure.message)), (
      response,
    ) {
      var newFolder = response.data;

      // Fix: Ensure parentFolderId is set correctly if missing in response
      if (targetParentId != null &&
          (newFolder.parentFolderId == null || newFolder.parentFolderId == 0)) {
        newFolder = newFolder.copyWith(parentFolderId: targetParentId);
      }

      _updateFolderCache([newFolder]);
      final currentState = state;
      if (currentState is DocumentFoldersLoaded) {
        List<FolderData> updatedSubfolders =
            currentState.currentFolderSubfolders;

        // Check if the new folder belongs to the currently viewed folder (or root)
        bool shouldAddToCurrentView = false;
        if (_selectedFolder == null) {
          // Viewing root: add if new folder is root
          if (targetParentId == null || targetParentId == 0) {
            shouldAddToCurrentView = true;
          }
        } else {
          // Viewing a folder: add if new folder is child of this folder
          if (targetParentId == _selectedFolder!.folderId) {
            shouldAddToCurrentView = true;
          }
        }

        if (shouldAddToCurrentView) {
          updatedSubfolders = List.from(currentState.currentFolderSubfolders)
            ..add(newFolder);
        }

        emitState(
          currentState.copyWith(
            folders: List.from(_allFolders),
            currentFolderSubfolders: updatedSubfolders,
          ),
        );
      } else {
        emitState(
          DocumentFoldersLoaded(
            folders: _allFolders,
            currentFolderFiles: [],
            currentFolderSubfolders: [],
          ),
        );
      }
    });
  }

  /// Updates a folder's name.
  Future<void> updateFolder({
    required int folderId,
    required String folderName,
  }) async {
    final params = UpdateFolderParams(id: folderId, folderName: folderName);

    final result = await repository.updateFolder(params);
    result.fold((failure) => emitState(DocumentError(failure.message)), (_) {
      final folderIndex = _allFolders.indexWhere((f) => f.folderId == folderId);
      if (folderIndex != -1) {
        final updatedFolder = _allFolders[folderIndex].copyWith(
          folderName: folderName,
        );
        _updateFolderCache([updatedFolder]);

        final currentState = state;
        if (currentState is DocumentFoldersLoaded) {
          final updatedSubfolders =
              currentState.currentFolderSubfolders.map((f) {
                return f.folderId == folderId ? updatedFolder : f;
              }).toList();

          final updatedSelectedFolder =
              currentState.selectedFolder?.folderId == folderId
                  ? updatedFolder
                  : currentState.selectedFolder;

          emitState(
            currentState.copyWith(
              folders: List.from(_allFolders),
              currentFolderSubfolders: updatedSubfolders,
              selectedFolder: updatedSelectedFolder,
            ),
          );
        }
      }
    });
  }

  /// Deletes a folder.
  Future<void> deleteFolder(int folderId) async {
    final result = await repository.deleteFolder(folderId);
    result.fold((failure) => emitState(DocumentError(failure.message)), (_) {
      _allFolders.removeWhere((f) => f.folderId == folderId);
      final currentState = state;
      if (currentState is DocumentFoldersLoaded) {
        if (_selectedFolder?.folderId == folderId) {
          _selectedFolder = null;
          final rootFolders =
              _allFolders
                  .where(
                    (f) => f.parentFolderId == null || f.parentFolderId == 0,
                  )
                  .toList();
          emitState(
            DocumentFoldersLoaded(
              folders: _allFolders,
              currentFolderFiles: currentState.currentFolderFiles,
              currentFolderSubfolders: rootFolders,
            ),
          );
        } else {
          final updatedSubfolders =
              currentState.currentFolderSubfolders
                  .where((f) => f.folderId != folderId)
                  .toList();
          emitState(
            currentState.copyWith(
              folders: List.from(_allFolders),
              currentFolderSubfolders: updatedSubfolders,
            ),
          );
        }
      }
    });
  }

  /// Moves a folder to a different parent folder.
  Future<void> moveFolder({
    required int folderId,
    required int targetParentId,
  }) async {
    emitState(DocumentFolderMoving());

    final params = MoveFolderParams(
      folderId: folderId,
      parentId: targetParentId,
    );

    final result = await repository.moveFolder(params);
    result.fold((failure) => emitState(DocumentError(failure.message)), (_) {
      loadAllFolders();
    });
  }
}
