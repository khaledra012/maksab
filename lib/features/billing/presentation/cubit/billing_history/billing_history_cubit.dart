import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:maksab/features/billing/data/models/billing_response.dart';
import 'package:maksab/features/billing/data/models/sub_package_history_response.dart';
import 'package:maksab/features/billing/data/repositories/billing_repository.dart';

part 'billing_history_state.dart';

@injectable
class BillingHistoryCubit extends Cubit<BillingHistoryState> {
  final BillingRepository billingRepository;

  final Map<int, List<BillingData>> _billingMap = {};
  final Map<int, List<SubPackageHistoryData>> _subPackageHistoryMap = {};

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
      emit(
        BillingHistorySuccess(
          billingMap: Map.from(_billingMap),
          subPackageHistoryMap: Map.from(_subPackageHistoryMap),
        ),
      );
    });
  }

  Future<void> getSubPackageHistory(int historyId) async {
    // We don't want to emit a global loading state that clears the whole UI,
    // but the success state will be updated. The UI for the specific record
    // should handle its own local loading if needed, or we can use the success state.
    // For now, let's just fetch and update the map.
    final response = await billingRepository.getSubPackageHistory(historyId);
    if (isClosed) return;
    response.fold((failure) {
      // Handle error if needed, maybe a toast?
    }, (subHistory) {
      _subPackageHistoryMap[historyId] = subHistory.data;
      emit(
        BillingHistorySuccess(
          billingMap: Map.from(_billingMap),
          subPackageHistoryMap: Map.from(_subPackageHistoryMap),
        ),
      );
    });
  }
}
