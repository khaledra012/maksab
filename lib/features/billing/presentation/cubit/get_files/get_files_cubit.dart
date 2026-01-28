import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadween/features/billing/data/models/file_response.dart';
import 'package:tadween/features/billing/data/repositories/billing_repository.dart';
part 'get_files_state.dart';

@injectable
class GetFilesCubit extends Cubit<GetFilesState> {
  final BillingRepository billingRepository;

  GetFilesCubit({required this.billingRepository}) : super(GetFilesInitial());

  Future<void> getFiles(ClientFileParams params) async {
    emit(GetFilesLoading());
    final response = await billingRepository.getClientFiles(params);
    response.fold((failure) => emit(GetFilesError(failure.message)), (files) {
      log("get files: ${files.data}");
      emit(GetFilesSuccess(files: files.data));
    });
  }
}
