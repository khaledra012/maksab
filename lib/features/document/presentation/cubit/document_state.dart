part of 'document_cubit.dart';

abstract class DocumentState extends Equatable {
  const DocumentState();

  @override
  List<Object?> get props => [];
}

class DocumentInitial extends DocumentState {}

class DocumentLoading extends DocumentState {}

class DocumentFoldersLoaded extends DocumentState {
  final List<FolderData> folders;
  final FolderData? selectedFolder;
  final List<FileData> currentFolderFiles;
  final List<FolderData> currentFolderSubfolders;

  const DocumentFoldersLoaded({
    required this.folders,
    this.selectedFolder,
    required this.currentFolderFiles,
    required this.currentFolderSubfolders,
  });

  @override
  List<Object?> get props => [
    folders,
    selectedFolder,
    currentFolderFiles,
    currentFolderSubfolders,
  ];

  DocumentFoldersLoaded copyWith({
    List<FolderData>? folders,
    FolderData? selectedFolder,
    List<FileData>? currentFolderFiles,
    List<FolderData>? currentFolderSubfolders,
  }) {
    return DocumentFoldersLoaded(
      folders: folders ?? this.folders,
      selectedFolder: selectedFolder ?? this.selectedFolder,
      currentFolderFiles: currentFolderFiles ?? this.currentFolderFiles,
      currentFolderSubfolders:
          currentFolderSubfolders ?? this.currentFolderSubfolders,
    );
  }
}

class DocumentError extends DocumentState {
  final String message;

  const DocumentError(this.message);

  @override
  List<Object?> get props => [message];
}

class DocumentUploading extends DocumentState {
  final String fileName;
  final double progress;
  final int uploadedChunks;
  final int totalChunks;

  const DocumentUploading({
    required this.fileName,
    required this.progress,
    required this.uploadedChunks,
    required this.totalChunks,
  });

  @override
  List<Object?> get props => [fileName, progress, uploadedChunks, totalChunks];
}

class DocumentUploadSuccess extends DocumentState {
  final String fileName;

  const DocumentUploadSuccess(this.fileName);

  @override
  List<Object?> get props => [fileName];
}

class DocumentUploadError extends DocumentState {
  final String fileName;
  final String message;

  const DocumentUploadError({required this.fileName, required this.message});

  @override
  List<Object?> get props => [fileName, message];
}

class DocumentFolderCreating extends DocumentState {}

class DocumentFolderDeleting extends DocumentState {}

class DocumentFolderMoving extends DocumentState {}

class DocumentFileMoving extends DocumentState {}

class DocumentFileDeleting extends DocumentState {}

class DocumentFileUpdating extends DocumentState {}

class DocumentFolderUpdating extends DocumentState {}
