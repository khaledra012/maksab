part of 'get_contracts_cubit.dart';

class ContractsState extends Equatable {
  final RequestStatus allRequestStatus;
  final RequestStatus paginationRequestStatus;
  final List<ContractResult> contracts;
  final String generalErrorMessage;
  final String paginationErrorMessage;
  final int currentPage;
  final int lastPage;
  final int? previousContractsLength;

  const ContractsState({
    this.allRequestStatus = RequestStatus.initial,
    this.paginationRequestStatus = RequestStatus.initial,
    this.contracts = const <ContractResult>[],
    this.generalErrorMessage = '',
    this.paginationErrorMessage = '',
    this.currentPage = 1,
    this.lastPage = 1,
    this.previousContractsLength,
  });

  ContractsState copyWith({
    RequestStatus? allRequestStatus,
    RequestStatus? paginationRequestStatus,
    List<ContractResult>? contracts,
    String? generalErrorMessage,
    String? paginationErrorMessage,
    int? currentPage,
    int? lastPage,
    int? previousContractsLength,
  }) {
    return ContractsState(
      allRequestStatus: allRequestStatus ?? this.allRequestStatus,
      paginationRequestStatus:
          paginationRequestStatus ?? this.paginationRequestStatus,
      contracts: contracts ?? this.contracts,
      generalErrorMessage: generalErrorMessage ?? this.generalErrorMessage,
      paginationErrorMessage:
          paginationErrorMessage ?? this.paginationErrorMessage,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      previousContractsLength:
          previousContractsLength ?? this.previousContractsLength,
    );
  }

  @override
  List<Object?> get props => [
    allRequestStatus,
    paginationRequestStatus,
    List<ContractResult>.from(contracts),
    generalErrorMessage,
    paginationErrorMessage,
    currentPage,
    lastPage,
    previousContractsLength,
  ];
}
