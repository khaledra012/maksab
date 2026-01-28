part of 'reports_cubit.dart';

abstract class ReportsState extends Equatable {
  const ReportsState();

  @override
  List<Object> get props => [];
}

class ReportsInitial extends ReportsState {}

class ReportsLoading extends ReportsState {}

class ReportsSuccess extends ReportsState {
  final ReportConfigResponse response;

  const ReportsSuccess({required this.response});

  @override
  List<Object> get props => [response];
}

class ReportsFailure extends ReportsState {
  final String message;

  const ReportsFailure({required this.message});

  @override
  List<Object> get props => [message];
}

class ProfitLossLoading extends ReportsState {}

class ProfitLossSuccess extends ReportsState {
  final ProfitAndLossResponse response;

  const ProfitLossSuccess({required this.response});

  @override
  List<Object> get props => [response];
}

class ProfitLossFailure extends ReportsState {
  final String message;

  const ProfitLossFailure({required this.message});

  @override
  List<Object> get props => [message];
}

class BalanceSheetLoading extends ReportsState {}

class BalanceSheetSuccess extends ReportsState {
  final BalanceSheetResponse response;

  const BalanceSheetSuccess({required this.response});

  @override
  List<Object> get props => [response];
}

class BalanceSheetFailure extends ReportsState {
  final String message;

  const BalanceSheetFailure({required this.message});

  @override
  List<Object> get props => [message];
}

class CashFlowLoading extends ReportsState {}

class CashFlowSuccess extends ReportsState {
  final CashFlowResponse response;

  const CashFlowSuccess({required this.response});

  @override
  List<Object> get props => [response];
}

class CashFlowFailure extends ReportsState {
  final String message;

  const CashFlowFailure({required this.message});

  @override
  List<Object> get props => [message];
}

class TrialBalanceLoading extends ReportsState {}

class TrialBalanceSuccess extends ReportsState {
  final TrialBalanceResponse response;

  const TrialBalanceSuccess({required this.response});

  @override
  List<Object> get props => [response];
}

class TrialBalanceFailure extends ReportsState {
  final String message;

  const TrialBalanceFailure({required this.message});

  @override
  List<Object> get props => [message];
}

class ReportsSmartAnalysisLoading extends ReportsState {}

class ReportsSmartAnalysisSuccess extends ReportsState {
  final AnalysisResult analysis;

  const ReportsSmartAnalysisSuccess({required this.analysis});

  @override
  List<Object> get props => [analysis];
}

class ReportsSmartAnalysisFailure extends ReportsState {
  final String message;

  const ReportsSmartAnalysisFailure({required this.message});

  @override
  List<Object> get props => [message];
}

class ReportsUsageLimitReached extends ReportsState {
  final String message;

  const ReportsUsageLimitReached({required this.message});

  @override
  List<Object> get props => [message];
}
