import 'dart:io';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:maksab/core/enums/file_action.dart';
import 'package:maksab/features/document/data/models/all_folders_response.dart';
import 'package:maksab/features/document/data/params/all_folder_params.dart';
import 'package:maksab/features/document/data/params/create_folder_params.dart';
import 'package:maksab/features/document/data/params/move_file_params.dart';
import 'package:maksab/features/document/data/params/move_folder_params.dart';
import 'package:maksab/features/document/data/params/show_folder_files.dart';
import 'package:maksab/features/document/data/params/show_folder_params.dart';
import 'package:maksab/features/document/data/params/update_file_params.dart';
import 'package:maksab/features/document/data/params/update_folder_params.dart';
import 'package:maksab/features/document/data/repositories/document_repository.dart';
import 'package:maksab/features/document/presentation/services/chunked_upload_service.dart';

part 'document_state.dart';
part 'parts/folder_operations.dart';
part 'parts/file_operations.dart';
part 'parts/upload_operations.dart';

@injectable
class DocumentCubit extends Cubit<DocumentState> {
  final DocumentRepository repository;
  final ChunkedUploadService uploadService;

  DocumentCubit({required this.repository, required this.uploadService})
    : super(DocumentInitial());

  int? _contractId;
  String? _folderNameFilter;
  final List<FolderData> _allFolders = [];
  FolderData? _selectedFolder;

  /// Initializes the cubit with the contract ID and loads the initial folder structure.
  Future<void> initialize(int contractId, {String? folderName}) async {
    _contractId = contractId;
    _folderNameFilter = folderName;
    await loadAllFolders();
  }

  /// Helper method to allow parts to emit states.
  void emitState(DocumentState state) => emit(state);

  /// Updates the internal folder cache with new folders, avoiding duplicates.
  void _updateFolderCache(List<FolderData> newFolders) {
    for (var folder in newFolders) {
      final index = _allFolders.indexWhere((f) => f.folderId == folder.folderId);
      if (index != -1) {
        _allFolders[index] = folder; // Update existing
      } else {
        _allFolders.add(folder); // Add new
      }
    }
  }
}
