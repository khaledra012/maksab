import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:maksab/features/home/data/repositories/home_repository.dart';

part 'renewal_request_state.dart';

@injectable
class RenewalRequestCubit extends Cubit<RenewalRequestState> {
  final HomeRepository homeRepository;
  RenewalRequestCubit({required this.homeRepository})
    : super(RenewalRequestInitial());
  Future<void> renewalRequest({
    required String contractId,
    required String months,
    required RenewalRequestType type,
  }) async {
    emit(RenewalRequestLoading());
    final result = await homeRepository.renewalRequest(
      RenewalRequestParams(contractId: contractId, months: months, type: type),
    );
    result.fold((l) => emit(RenewalRequestFailure(message: l.message)), (r) {
      emit(const RenewalRequestSuccess());
    });
  }
}
