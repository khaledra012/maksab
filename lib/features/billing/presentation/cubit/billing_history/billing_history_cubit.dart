import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/features/billing/data/models/billing_response.dart';
import 'package:tadween/features/billing/data/repositories/billing_repository.dart';

part 'billing_history_state.dart';

@injectable
class BillingHistoryCubit extends Cubit<BillingHistoryState> {
  final BillingRepository billingRepository;

  final Map<int, List<BillingData>> _billingMap = {};

  BillingHistoryCubit({required this.billingRepository})
    : super(BillingHistoryInitial());

  Future<void> getBillingHistory(int contractId) async {
    emit(BillingHistoryLoading());
    final response = await billingRepository.getBillingHistory(contractId);
    if (isClosed) return;
    response.fold((failure) => emit(BillingHistoryError(failure.message)), (
      billingHistory,
    ) {
      _billingMap[contractId] = billingHistory.data;
      emit(BillingHistorySuccess(Map.from(_billingMap)));
    });
  }
}
