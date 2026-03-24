import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:maksab/core/enums/client_file_type.dart';
import 'package:maksab/core/enums/file_action.dart';
import 'package:maksab/core/enums/file_type.dart';
import 'package:maksab/core/error/exceptions.dart';
import 'package:maksab/core/error/failures.dart';
import 'package:maksab/core/util/network/data_source_result.dart';
import 'package:maksab/features/billing/data/datasources/billing_remote_data_source.dart';
import 'package:maksab/features/billing/data/models/billing_response.dart';
import 'package:maksab/features/billing/data/models/sub_package_history_response.dart';
import 'package:maksab/features/billing/data/models/file_response.dart';
import 'package:maksab/features/billing/data/models/read_file_response.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';

abstract class BillingRepository {
  Future<Either<Failure, BillingResponse>> getBillingHistory(int contractId);
  Future<Either<Failure, SubPackageHistoryResponse>> getSubPackageHistory(
    int historyId,
  );
  Future<Either<Failure, FilesResponse>> getClientFiles(
    ClientFileParams params,
  );

  Future<Either<Failure, ReadFileResponse>> readClientFile(
    ReadClientFileParams params,
  );
}

@LazySingleton(as: BillingRepository)
class BillingRepositoryImpl implements BillingRepository {
  final BillingRemoteDataSource billingRemoteDataSource;
  BillingRepositoryImpl(this.billingRemoteDataSource);

  @override
  Future<Either<Failure, BillingResponse>> getBillingHistory(int contractId) {
    return billingRemoteDataSource
        .getBillingHistory(contractId)
        .mapError((json) => BillingResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, SubPackageHistoryResponse>> getSubPackageHistory(
    int historyId,
  ) {
    return billingRemoteDataSource
        .getSubPackageHistory(historyId)
        .mapError((json) => SubPackageHistoryResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, FilesResponse>> getClientFiles(
    ClientFileParams params,
  ) async {
    return billingRemoteDataSource
        .getClientFiles(params)
        .mapError((json) => FilesResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, ReadFileResponse>> readClientFile(
    ReadClientFileParams params,
  ) async {
    try {
      final Response response = await billingRemoteDataSource.readClientFile(
        params,
      );

      final body = response.data!; // ResponseBody (stream)

      // Create temp file
      final dir = await getTemporaryDirectory();
      final filePath = '${dir.path}/client_file_${params.id}';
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
        originalName = 'file_${params.id}';
        if (extension != null) {
          originalName = '$originalName.$extension';
          if (fileType == FileType.other) {
            fileType = FileType.fromExtension(originalName);
          }
        } else if (fileType != FileType.other) {
          originalName = 'file_${params.id}.${fileType.toServerString()}';
        }
      }

      // Build data
      final readFileData = ReadFileData(
        fileId: params.id,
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
      if (e.response?.statusCode == 404) {
        return Left(ServerFailure(message: LocaleKeys.file_not_found.tr()));
      }
      return Left(ServerFailure(message: e.message ?? e.toString()));
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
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

class ClientFileParams {
  final int id;
  final ClientFileType type;
  final int? service;

  const ClientFileParams({required this.id, required this.type, this.service});

  Map<String, dynamic> get toQuery => {
    'Type': type.toServerString(),
    if (service != null) 'Service': service,
  };
}

class ReadClientFileParams {
  final int id;
  final FileAction type;
  final String? xT;
  final String? originalFileName;
  final String? method;
  const ReadClientFileParams({
    required this.id,
    required this.type,
    this.xT,
    this.originalFileName,
    this.method,
  });

  Map<String, dynamic> get toParams => {
    'Id': id,
    'Type': type.toServerString(),
    'X-T': xT,
    if (method != null) 'Method': method,
  };
}
