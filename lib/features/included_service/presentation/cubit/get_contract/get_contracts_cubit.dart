import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/error/failures.dart';
import 'package:tadween/core/util/request_status.dart';
import 'package:tadween/features/included_service/data/models/contract_response.dart';
import 'package:tadween/features/included_service/data/repositories/included_service_repository.dart';
import 'package:tadween/features/auth/presentation/cubit/login_info/login_info_cubit.dart';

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

  Future<void> getContractsFirstTime() async {
    emit(
      state.copyWith(
        allRequestStatus: RequestStatus.loading,
        contracts: <ContractResult>[],
        currentPage: 1,
        lastPage: 1,
      ),
    );
    final Either<Failure, ContractResponse> result = await repository
        .getContracts(
          ContractParams(
            id: loginInfoCubit.user?.id ?? 0,
            limit: 8,
            page: state.currentPage,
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
      (ContractResponse response) => emit(
        state.copyWith(
          allRequestStatus: RequestStatus.success,
          contracts: response.data.results,
          currentPage: response.data.meta.page.toInt(),
          lastPage:
              response.data.meta.hasNextPage
                  ? response.data.meta.nextPage.toInt()
                  : response.data.meta.page.toInt(),
        ),
      ),
    );
  }

  Future<void> loadMoreContracts() async {
    emit(state.copyWith(previousContractsLength: state.contracts.length));
    if (state.currentPage >= state.lastPage) {
      return;
    }
    emit(
      state.copyWith(
        currentPage: state.currentPage + 1,
        paginationRequestStatus: RequestStatus.loading,
      ),
    );

    final Either<Failure, ContractResponse> result = await repository
        .getContracts(
          ContractParams(
            id: loginInfoCubit.user?.id ?? 0,
            page: state.currentPage,
            limit: 8,
          ),
        );
    if (isClosed) return;
    result.fold(
      (Failure failure) => emit(
        state.copyWith(
          currentPage: state.currentPage - 1,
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
