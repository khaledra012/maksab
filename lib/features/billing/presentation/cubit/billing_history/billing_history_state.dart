part of 'billing_history_cubit.dart';

abstract class BillingHistoryState extends Equatable {
  const BillingHistoryState();

  @override
  List<Object?> get props => [];
}

class BillingHistoryInitial extends BillingHistoryState {}

class BillingHistoryLoading extends BillingHistoryState {}

class BillingHistorySuccess extends BillingHistoryState {
  final Map<int, List<BillingData>> billingMap;

  const BillingHistorySuccess(this.billingMap);

  @override
  List<Object?> get props => [billingMap];
}

class BillingHistoryError extends BillingHistoryState {
  final String message;
  const BillingHistoryError(this.message);

  @override
  List<Object?> get props => [message];
}
