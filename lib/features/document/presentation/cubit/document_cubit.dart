import 'dart:io';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadween/core/enums/file_action.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/data/params/all_folder_params.dart';
import 'package:tadween/features/document/data/params/create_folder_params.dart';
import 'package:tadween/features/document/data/params/move_file_params.dart';
import 'package:tadween/features/document/data/params/move_folder_params.dart';
import 'package:tadween/features/document/data/params/show_folder_files.dart';
import 'package:tadween/features/document/data/params/show_folder_params.dart';
import 'package:tadween/features/document/data/params/update_file_params.dart';
import 'package:tadween/features/document/data/params/update_folder_params.dart';
import 'package:tadween/features/document/data/repositories/document_repository.dart';
import 'package:tadween/features/document/presentation/services/chunked_upload_service.dart';
part 'document_state.dart';

@injectable
class DocumentCubit extends Cubit<DocumentState> {
  final DocumentRepository repository;
  final ChunkedUploadService uploadService;

  DocumentCubit({required this.repository, required this.uploadService})
    : super(DocumentInitial());

  int? _contractId;
  String? _folderNameFilter;
  List<FolderData> _allFolders = [];
  FolderData? _selectedFolder;

  /// Initializes the cubit with the contract ID and loads the initial folder structure.
  Future<void> initialize(int contractId, {String? folderName}) async {
    _contractId = contractId;
    _folderNameFilter = folderName;
    await loadAllFolders();
  }

  /// Loads all folders for the current contract.
  Future<void> loadAllFolders() async {
    if (_contractId == null) return;

    emit(DocumentLoading());
    final params = AllFolderParams(
      contractId: _contractId!,
      name: _folderNameFilter,
      page: 1,
      limit: 100,
    );

    final result = await repository.getAllFolders(params);
    result.fold((failure) => emit(DocumentError(failure.message)), (response) {
      _allFolders = response.data.folders;

      final subfolders =
          _folderNameFilter != null
              ? _allFolders
              : _allFolders
                  .where(
                    (f) => f.parentFolderId == null || f.parentFolderId == 0,
                  )
                  .toList();

      emit(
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
    emit(DocumentLoading());

    final params = ShowFolderParams(
      folderId: folder.folderId.toInt(),
      contractId: _contractId!,
    );

    final result = await repository.showFolders(params);
    result.fold((failure) => emit(DocumentError(failure.message)), (response) {
      emit(
        DocumentFoldersLoaded(
          folders: _allFolders,
          selectedFolder: folder,
          currentFolderFiles: response.data.files,
          currentFolderSubfolders: response.data.folders,
        ),
      );
    });
  }

  /// Loads the files and subfolders for a given folder.
  Future<void> loadFolderFiles(int folderId) async {
    if (_contractId == null) return;

    emit(DocumentLoading());

    final params = ShowFolderFiles(id: folderId, type: FileAction.view);

    final result = await repository.showFolderFiles(params);
    result.fold((failure) => emit(DocumentError(failure.message)), (response) {
      final currentState = state;
      if (currentState is DocumentFoldersLoaded) {
        emit(
          currentState.copyWith(
            currentFolderFiles: response.data.files,
            currentFolderSubfolders: response.data.folders,
          ),
        );
      }
    });
  }

  /// Creates a new folder.
  Future<void> createFolder({required String folderName, int? parentId}) async {
    if (_contractId == null) return;

    emit(DocumentFolderCreating());

    final targetParentId = parentId ?? _selectedFolder?.folderId.toInt();

    final params = CreateFolderParams(
      folderName: folderName,
      contractId: _contractId!,
      parentId: targetParentId,
    );

    final result = await repository.createFolders(params);
    result.fold((failure) => emit(DocumentError(failure.message)), (response) {
      var newFolder = response.data;

      // Fix: Ensure parentFolderId is set correctly if missing in response
      if (targetParentId != null &&
          (newFolder.parentFolderId == null || newFolder.parentFolderId == 0)) {
        newFolder = newFolder.copyWith(parentFolderId: targetParentId);
      }

      _allFolders.add(newFolder);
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

        emit(
          currentState.copyWith(
            folders: List.from(_allFolders),
            currentFolderSubfolders: updatedSubfolders,
          ),
        );
      } else {
        emit(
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
    // Remove emit(DocumentFolderUpdating()) to avoid UI flicker
    // emit(DocumentFolderUpdating());

    final params = UpdateFolderParams(id: folderId, folderName: folderName);

    final result = await repository.updateFolder(params);
    result.fold((failure) => emit(DocumentError(failure.message)), (_) {
      final folderIndex = _allFolders.indexWhere((f) => f.folderId == folderId);
      if (folderIndex != -1) {
        final updatedFolder = _allFolders[folderIndex].copyWith(
          folderName: folderName,
        );
        _allFolders[folderIndex] = updatedFolder;

        final currentState = state;
        if (currentState is DocumentFoldersLoaded) {
          // Update the folder in the subfolders list if present
          final updatedSubfolders =
              currentState.currentFolderSubfolders.map((f) {
                return f.folderId == folderId ? updatedFolder : f;
              }).toList();

          // Update selectedFolder if it's the one being renamed
          final updatedSelectedFolder =
              currentState.selectedFolder?.folderId == folderId
                  ? updatedFolder
                  : currentState.selectedFolder;

          emit(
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
    // Remove emit(DocumentFolderDeleting()) to avoid UI flicker
    // emit(DocumentFolderDeleting());

    final result = await repository.deleteFolder(folderId);
    result.fold((failure) => emit(DocumentError(failure.message)), (_) {
      _allFolders.removeWhere((f) => f.folderId == folderId);
      final currentState = state;
      if (currentState is DocumentFoldersLoaded) {
        if (_selectedFolder?.folderId == folderId) {
          _selectedFolder = null;
          // Show root folders and files
          final rootFolders =
              _allFolders
                  .where(
                    (f) => f.parentFolderId == null || f.parentFolderId == 0,
                  )
                  .toList();
          emit(
            DocumentFoldersLoaded(
              folders: _allFolders,
              currentFolderFiles: currentState.currentFolderFiles,
              currentFolderSubfolders: rootFolders,
            ),
          );
        } else {
          // Update currentFolderSubfolders if we're viewing a folder
          final updatedSubfolders =
              currentState.currentFolderSubfolders
                  .where((f) => f.folderId != folderId)
                  .toList();
          emit(
            currentState.copyWith(
              folders: List.from(_allFolders),
              currentFolderSubfolders: updatedSubfolders,
            ),
          );
        }
      }
    });
  }

  /// Updates a file's name.
  Future<void> updateFile({
    required int fileId,
    required String fileName,
  }) async {
    emit(DocumentFileUpdating());

    final params = UpdateFileParams(id: fileId, folderName: fileName);

    final result = await repository.updateFile(params);
    result.fold((failure) => emit(DocumentError(failure.message)), (_) {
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
    // Remove emit(DocumentFileDeleting()) to avoid UI flicker
    // emit(DocumentFileDeleting());

    final result = await repository.deleteFile(fileId);
    result.fold((failure) => emit(DocumentError(failure.message)), (_) {
      final currentState = state;
      if (currentState is DocumentFoldersLoaded) {
        final updatedFiles =
            currentState.currentFolderFiles
                .where((f) => f.fileId != fileId)
                .toList();
        emit(currentState.copyWith(currentFolderFiles: updatedFiles));
      }
    });
  }

  /// Moves a file to a different folder.
  Future<void> moveFile({
    required int fileId,
    required int targetFolderId,
  }) async {
    emit(DocumentFileMoving());

    final params = MoveFileParams(fileId: fileId, folderId: targetFolderId);

    final result = await repository.moveFile(params);
    result.fold((failure) => emit(DocumentError(failure.message)), (_) {
      // Refresh the current view
      if (_selectedFolder != null) {
        selectFolder(_selectedFolder!);
      } else {
        // If viewing root, refresh root view
        loadAllFolders();
      }
    });
  }

  /// Moves a folder to a different parent folder.
  Future<void> moveFolder({
    required int folderId,
    required int targetParentId,
  }) async {
    emit(DocumentFolderMoving());

    final params = MoveFolderParams(
      folderId: folderId,
      parentId: targetParentId,
    );

    final result = await repository.moveFolder(params);
    result.fold((failure) => emit(DocumentError(failure.message)), (_) {
      loadAllFolders();
    });
  }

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
          emit(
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

      emit(DocumentUploadSuccess(file.path.split('/').last));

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
      emit(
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
        emit(currentState);
      } else {
        emit(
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
