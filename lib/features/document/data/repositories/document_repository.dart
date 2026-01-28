import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:tadween/core/enums/file_type.dart';
import 'package:tadween/core/error/exceptions.dart';
import 'package:tadween/core/error/failures.dart';
import 'package:tadween/core/util/network/data_source_result.dart';
import 'package:tadween/features/billing/data/models/read_file_response.dart';
import 'package:tadween/features/document/data/datasources/document_remote_data_source.dart';
import 'package:tadween/features/document/data/models/all_folders_response.dart';
import 'package:tadween/features/document/data/models/create_folder_response.dart';
import 'package:tadween/features/document/data/models/show_folder_response.dart';
import 'package:tadween/features/document/data/params/all_folder_params.dart';
import 'package:tadween/features/document/data/params/create_folder_params.dart';
import 'package:tadween/features/document/data/params/merge_chunks_params.dart';
import 'package:tadween/features/document/data/params/read_document_file_params.dart';
import 'package:tadween/features/document/data/params/show_folder_params.dart';
import 'package:tadween/features/document/data/params/upload_file_chunk_params.dart';

import 'package:tadween/features/document/data/params/move_file_params.dart';
import 'package:tadween/features/document/data/params/move_folder_params.dart';
import 'package:tadween/features/document/data/params/show_folder_files.dart';
import 'package:tadween/features/document/data/params/update_file_params.dart';
import 'package:tadween/features/document/data/params/update_folder_params.dart';

abstract class DocumentRepository {
  Future<Either<Failure, AllFoldersResponse>> getAllFolders(
    AllFolderParams params,
  );
  Future<Either<Failure, ShowFolderResponse>> showFolders(
    ShowFolderParams params,
  );
  Future<Either<Failure, CreateFolderResponse>> createFolders(
    CreateFolderParams params,
  );
  Future<Either<Failure, Unit>> updateFolder(UpdateFolderParams params);
  Future<Either<Failure, Unit>> deleteFolder(int params);
  Future<Either<Failure, Unit>> moveFolder(MoveFolderParams params);

  // Files
  Future<Either<Failure, ShowFolderResponse>> showFolderFiles(
    ShowFolderFiles params,
  );
  Future<Either<Failure, Unit>> updateFile(UpdateFileParams params);
  Future<Either<Failure, Unit>> deleteFile(int id);
  Future<Either<Failure, Unit>> moveFile(MoveFileParams params);
  Future<Either<Failure, ReadFileResponse>> readFile(
    ReadDocumentFileParams params,
  );

  // Upload
  Future<Either<Failure, Unit>> uploadFileChunk(UploadFileChunkParams params);
  Future<Either<Failure, Unit>> mergeChunks(MergeChunksParams params);
}

@LazySingleton(as: DocumentRepository)
class DocumentRepositoryImpl implements DocumentRepository {
  final DocumentRemoteDataSource documentRemoteDataSource;

  DocumentRepositoryImpl({required this.documentRemoteDataSource});

  @override
  Future<Either<Failure, CreateFolderResponse>> createFolders(
    CreateFolderParams params,
  ) async {
    return await documentRemoteDataSource
        .createFolders(params)
        .mapError((json) => CreateFolderResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, AllFoldersResponse>> getAllFolders(
    AllFolderParams params,
  ) async {
    return await documentRemoteDataSource
        .getAllFolders(params)
        .mapError((json) => AllFoldersResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, ShowFolderResponse>> showFolders(
    ShowFolderParams params,
  ) async {
    return await documentRemoteDataSource
        .showFolders(params)
        .mapError((json) => ShowFolderResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, Unit>> deleteFolder(int id) async {
    return await documentRemoteDataSource
        .deleteFolder(id)
        .mapError((_) => unit);
  }

  @override
  Future<Either<Failure, Unit>> moveFolder(MoveFolderParams params) async {
    return await documentRemoteDataSource
        .moveFolder(params)
        .mapError((_) => unit);
  }

  @override
  Future<Either<Failure, Unit>> updateFolder(UpdateFolderParams params) async {
    return await documentRemoteDataSource
        .updateFolder(params)
        .mapError((_) => unit);
  }

  @override
  Future<Either<Failure, ShowFolderResponse>> showFolderFiles(
    ShowFolderFiles params,
  ) async {
    return await documentRemoteDataSource
        .showFolderFiles(params)
        .mapError((json) => ShowFolderResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, Unit>> updateFile(UpdateFileParams params) async {
    return await documentRemoteDataSource
        .updateFile(params)
        .mapError((_) => unit);
  }

  @override
  Future<Either<Failure, Unit>> deleteFile(int id) async {
    return await documentRemoteDataSource.deleteFile(id).mapError((_) => unit);
  }

  @override
  Future<Either<Failure, Unit>> moveFile(MoveFileParams params) async {
    return await documentRemoteDataSource
        .moveFile(params)
        .mapError((_) => unit);
  }

  @override
  Future<Either<Failure, Unit>> uploadFileChunk(
    UploadFileChunkParams params,
  ) async {
    return await documentRemoteDataSource
        .uploadFileChunk(params)
        .mapError((_) => unit);
  }

  @override
  Future<Either<Failure, Unit>> mergeChunks(MergeChunksParams params) async {
    return await documentRemoteDataSource
        .mergeChunks(params)
        .mapError((_) => unit);
  }

  @override
  Future<Either<Failure, ReadFileResponse>> readFile(
    ReadDocumentFileParams params,
  ) async {
    try {
      final Response<ResponseBody> response = await documentRemoteDataSource
          .readFile(params);

      final body = response.data!; // ResponseBody (stream)

      // Create temp file
      final dir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath = '${dir.path}/document_file_$timestamp';
      final file = File(filePath);
      final sink = file.openWrite();

      // Write streaming chunks to file
      await body.stream
          .listen(
            (chunk) => sink.add(chunk),
            onDone: () => sink.close(),
            onError: (e) {
              sink.close();
              throw e;
            },
            cancelOnError: true,
          )
          .asFuture();

      // Detect MIME type
      final mimeType =
          response.headers.value('content-type') ?? 'application/octet-stream';

      var fileType = FileType.fromMimeType(mimeType);

      // Determine extension
      final extension = _getExtensionFromMimeType(mimeType);

      // Determine file name
      String originalName;
      if (params.originalFileName != null &&
          params.originalFileName!.isNotEmpty) {
        originalName = params.originalFileName!;
        if (fileType == FileType.other) {
          fileType = FileType.fromExtension(originalName);
        }
        if (!originalName.contains('.')) {
          final ext =
              extension ??
              (fileType != FileType.other ? fileType.toServerString() : null);
          if (ext != null) {
            originalName = '$originalName.$ext';
          }
        }
      } else {
        originalName = 'document_file_$timestamp';
        if (extension != null) {
          originalName = '$originalName.$extension';
          if (fileType == FileType.other) {
            fileType = FileType.fromExtension(originalName);
          }
        } else if (fileType != FileType.other) {
          originalName =
              'document_file_$timestamp.${fileType.toServerString()}';
        }
      }

      // Build data
      final readFileData = ReadFileData(
        fileId: params.fileId,
        fileName: originalName,
        originalName: originalName,
        filePath: filePath,
        fileMimeType: mimeType,
        fileType: fileType,
        fileUploadType: 'document',
      );

      return Right(
        ReadFileResponse(
          message: 'Success',
          error: false,
          status: 'success',
          command: null,
          code: 200,
          data: readFileData,
        ),
      );
    } on DioException catch (e) {
      // Handle 404 specifically with a user-friendly message
      if (e.response?.statusCode == 404) {
        return Left(
          ServerFailure(
            message: 'File not found. It may have been deleted or moved.',
          ),
        );
      }
      // Handle other DioExceptions
      return Left(ServerFailure(message: e.message ?? 'Failed to load file'));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(
        ServerFailure(
          message: 'An unexpected error occurred while loading the file',
        ),
      );
    }
  }

  String? _getExtensionFromMimeType(String mimeType) {
    final mime = mimeType.toLowerCase();
    if (mime.startsWith('image/')) {
      if (mime.contains('jpeg')) return 'jpg';
      if (mime.contains('png')) return 'png';
      if (mime.contains('gif')) return 'gif';
      return 'img';
    }
    if (mime == 'application/pdf') return 'pdf';
    if (mime == 'application/msword') return 'doc';
    if (mime.contains('wordprocessingml')) return 'docx';
    if (mime == 'application/vnd.ms-excel') return 'xls';
    if (mime.contains('spreadsheetml')) return 'xlsx';
    if (mime.startsWith('video/')) {
      if (mime.contains('mp4')) return 'mp4';
      if (mime.contains('avi')) return 'avi';
      return 'mp4';
    }
    if (mime.startsWith('audio/')) {
      if (mime.contains('mpeg')) return 'mp3';
      if (mime.contains('wav')) return 'wav';
      return 'mp3';
    }
    return null;
  }
}
