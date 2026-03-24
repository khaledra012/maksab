import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:maksab/core/error/failures.dart';
import 'package:maksab/core/util/request_status.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/features/included_service/data/models/contract_response.dart';
import 'package:maksab/features/included_service/data/repositories/included_service_repository.dart';


part 'get_contracts_state.dart';

@injectable
class ContractsCubit extends Cubit<ContractsState> {
  final IncludedServiceRepository repository;
  final LoginInfoCubit loginInfoCubit;
  ContractsCubit({required this.repository, required this.loginInfoCubit})
    : super(const ContractsState());

  final ScrollController scrollController = ScrollController();
  int? previousContractsLength;

  void initScroll() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent) {
        loadMoreContracts();
      }
    });
  }

  void onSearch(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  Future<void> getContractsFirstTime({bool fetchAll = false}) async {
    previousContractsLength = null;
    emit(
      state.copyWith(
        allRequestStatus: RequestStatus.loading,
        contracts: <ContractResult>[],
        currentPage: 1,
        lastPage: 1,
        paginationRequestStatus: RequestStatus.initial,
        previousContractsLength: null,
      ),
    );

    // If fetchAll is true (used by IncludedService screen), use a large limit
    // otherwise use the standard pagination limit (e.g., 10 or 8)
    final int limit = fetchAll ? 1000 : 10;

    final Either<Failure, ContractResponse> result = await repository
        .getContracts(
          ContractParams(
            id: loginInfoCubit.user?.id ?? 0,
            limit: limit,
            page: 1,
          ),
        );
    if (isClosed) return;
    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          allRequestStatus: RequestStatus.error,
          generalErrorMessage: failure.message,
        ),
      ),
      (ContractResponse response) {
        final summary = response.data.summary;
        final allContracts = response.data.results;

        // Build client-side summary as fallback when API doesn't return summary
        final clientSideContracts =
            summary.totalContracts > 0
                ? summary.totalContracts
                : allContracts.length;
        final clientSideMain =
            summary.totalMainPackages > 0
                ? summary.totalMainPackages
                : allContracts.where((c) => c.package != null).length;
        final clientSideActive =
            summary.totalActive > 0
                ? summary.totalActive
                : allContracts
                    .where(
                      (c) =>
                          c.package != null &&
                          !c.package!.isExpired &&
                          !c.package!.isPending,
                    )
                    .length;
        final clientSideExpired =
            summary.totalExpired > 0
                ? summary.totalExpired
                : allContracts
                    .where((c) => c.package != null && c.package!.isExpired)
                    .length;

        emit(
          state.copyWith(
            allRequestStatus: RequestStatus.success,
            contracts: allContracts,
            currentPage: response.data.meta.page.toInt(),
            lastPage:
                response.data.meta.hasNextPage
                    ? response.data.meta.nextPage.toInt()
                    : response.data.meta.page.toInt(),
            summaryContracts: clientSideContracts,
            summaryMainPackages: clientSideMain,
            summaryActive: clientSideActive,
            summaryExpired: clientSideExpired,
          ),
        );
      },
    );
  }

  Future<void> loadMoreContracts() async {
    if (state.currentPage >= state.lastPage) {
      return;
    }
    if (state.paginationRequestStatus == RequestStatus.loading) {
      return;
    }

    previousContractsLength = state.contracts.length;
    emit(
      state.copyWith(
        paginationRequestStatus: RequestStatus.loading,
        previousContractsLength: previousContractsLength,
      ),
    );

    final Either<Failure, ContractResponse> result = await repository
        .getContracts(
          ContractParams(
            id: loginInfoCubit.user?.id ?? 0,
            page: state.currentPage + 1,
            limit: 10,
          ),
        );
    if (isClosed) return;
    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          paginationRequestStatus: RequestStatus.error,
          paginationErrorMessage: failure.message,
        ),
      ),
      (ContractResponse response) => emit(
        state.copyWith(
          paginationRequestStatus: RequestStatus.success,
          contracts: List.from(state.contracts + response.data.results),
          currentPage: response.data.meta.page.toInt(),
          lastPage:
              response.data.meta.hasNextPage
                  ? response.data.meta.nextPage.toInt()
                  : response.data.meta.page.toInt(),
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    scrollController.dispose();
    return super.close();
  }
}
