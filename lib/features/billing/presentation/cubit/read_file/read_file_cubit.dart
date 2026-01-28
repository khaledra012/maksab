import 'dart:developer';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/features/billing/data/models/read_file_response.dart';
import 'package:tadween/features/billing/data/repositories/billing_repository.dart';
import 'package:tadween/features/document/data/params/read_document_file_params.dart';
import 'package:tadween/features/document/data/repositories/document_repository.dart';
import 'package:tadween/core/enums/file_action.dart';
part 'read_file_state.dart';

@injectable
class ReadFileCubit extends Cubit<ReadFileState> {
  final BillingRepository billingRepository;
  final DocumentRepository documentRepository;

  ReadFileCubit({
    required this.billingRepository,
    required this.documentRepository,
  }) : super(ReadFileInitial());

  /// Reads a billing/client file
  Future<void> readClientFile(ReadClientFileParams params) async {
    emit(ReadFileLoading(action: params.type));
    final response = await billingRepository.readClientFile(params);
    response.fold(
      (failure) =>
          emit(ReadFileError(message: failure.message, action: params.type)),
      (readFile) {
        log("readFile: ${readFile.data.filePath}");
        emit(ReadFileSuccess(data: readFile.data, action: params.type));
      },
    );
  }

  /// Reads a document file
  Future<void> readDocumentFile(ReadDocumentFileParams params) async {
    emit(ReadFileLoading(action: params.type));
    final response = await documentRepository.readFile(params);
    response.fold(
      (failure) =>
          emit(ReadFileError(message: failure.message, action: params.type)),
      (readFile) {
        log("readDocumentFile: ${readFile.data}");
        emit(ReadFileSuccess(data: readFile.data, action: params.type));
      },
    );
  }
}
