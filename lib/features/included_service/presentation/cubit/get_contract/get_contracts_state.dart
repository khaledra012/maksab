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
  final String searchQuery;

  // Summary stats from API (or computed client-side as fallback)
  final int summaryContracts;
  final int summaryMainPackages;
  final int summaryActive;
  final int summaryExpired;

  const ContractsState({
    this.allRequestStatus = RequestStatus.initial,
    this.paginationRequestStatus = RequestStatus.initial,
    this.contracts = const <ContractResult>[],
    this.generalErrorMessage = '',
    this.paginationErrorMessage = '',
    this.currentPage = 1,
    this.lastPage = 1,
    this.previousContractsLength,
    this.searchQuery = '',
    this.summaryContracts = 0,
    this.summaryMainPackages = 0,
    this.summaryActive = 0,
    this.summaryExpired = 0,
  });

  /// Client-side filtered list based on search query
  List<ContractResult> get filteredContracts {
    if (searchQuery.isEmpty) return contracts;
    final q = searchQuery.toLowerCase();
    return contracts.where((c) {
      return c.contractTaskName.toLowerCase().contains(q) ||
          c.contractNumber.toString().contains(q);
    }).toList();
  }

  ContractsState copyWith({
    RequestStatus? allRequestStatus,
    RequestStatus? paginationRequestStatus,
    List<ContractResult>? contracts,
    String? generalErrorMessage,
    String? paginationErrorMessage,
    int? currentPage,
    int? lastPage,
    int? previousContractsLength,
    String? searchQuery,
    int? summaryContracts,
    int? summaryMainPackages,
    int? summaryActive,
    int? summaryExpired,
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
      searchQuery: searchQuery ?? this.searchQuery,
      summaryContracts: summaryContracts ?? this.summaryContracts,
      summaryMainPackages: summaryMainPackages ?? this.summaryMainPackages,
      summaryActive: summaryActive ?? this.summaryActive,
      summaryExpired: summaryExpired ?? this.summaryExpired,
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
    searchQuery,
    summaryContracts,
    summaryMainPackages,
    summaryActive,
    summaryExpired,
  ];
}
