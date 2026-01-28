import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/core/util/request_status.dart';
import 'package:tadween/core/widgets/app_error_widget.dart';
import 'package:tadween/core/widgets/app_spacer.dart';
import 'package:tadween/core/widgets/spinner_loading.dart';
import 'package:tadween/features/billing/data/models/billing_response.dart';
import 'package:tadween/features/billing/data/models/file_response.dart';
import 'package:tadween/features/billing/presentation/cubit/billing_history/billing_history_cubit.dart';
import 'package:tadween/features/billing/presentation/cubit/get_files/get_files_cubit.dart';
import 'package:tadween/features/billing/presentation/widgets/billing_card.dart';
import 'package:tadween/features/billing/presentation/widgets/bills_filter_bar.dart';
import 'package:tadween/features/included_service/presentation/cubit/get_contract/get_contracts_cubit.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/injection_container.dart';

class BillingAndInvoiceScreen extends StatelessWidget {
  const BillingAndInvoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.billing_and_invoice.tr())),
      body: MultiBlocProvider(
        providers: [
          BlocProvider(
            create:
                (_) =>
                    sl<ContractsCubit>()
                      ..initScroll()
                      ..getContractsFirstTime(),
          ),
          BlocProvider(create: (_) => sl<BillingHistoryCubit>()),
          BlocProvider(create: (_) => sl<GetFilesCubit>()),
        ],
        child: Builder(
          builder: (context) {
            final contractsCubit = context.read<ContractsCubit>();
            return Padding(
              padding: EdgeInsets.all(8.w),
              child: BlocListener<ContractsCubit, ContractsState>(
                listenWhen: (prev, curr) {
                  final initialLoaded =
                      curr.allRequestStatus == RequestStatus.success &&
                      prev.allRequestStatus != RequestStatus.success;
                  final newPageLoaded =
                      curr.paginationRequestStatus == RequestStatus.success &&
                      prev.contracts.length != curr.contracts.length;
                  return initialLoaded || newPageLoaded;
                },
                listener: (context, state) {
                  final billingCubit = context.read<BillingHistoryCubit>();
                  final previousLength =
                      contractsCubit.previousContractsLength ?? 0;
                  final newContracts =
                      state.contracts.skip(previousLength).toList();
                  for (var contract in newContracts) {
                    billingCubit.getBillingHistory(contract.contractId);
                  }
                },
                child: BlocBuilder<ContractsCubit, ContractsState>(
                  builder: (context, state) {
                    if (state.allRequestStatus == RequestStatus.loading) {
                      return const Center(child: SpinnerLoading());
                    }
                    if (state.allRequestStatus == RequestStatus.error) {
                      return Center(
                        child: AppErrorWidget(
                          errorMessage: state.generalErrorMessage,
                          onRetry: contractsCubit.getContractsFirstTime,
                        ),
                      );
                    }
                    if (state.allRequestStatus == RequestStatus.success) {
                      final contracts = state.contracts;
                      if (contracts.isEmpty) {
                        return Center(child: Text(LocaleKeys.no_services.tr()));
                      }
                      return Column(
                        children: [
                          const BillsFilterBar(),
                          AppSpacer(heightRatio: 0.5),
                          Expanded(
                            child: ListView.builder(
                              controller: contractsCubit.scrollController,
                              itemCount: contracts.length,
                              itemBuilder: (context, index) {
                                final contract = contracts[index];
                                return BlocSelector<
                                  BillingHistoryCubit,
                                  BillingHistoryState,
                                  List<BillingData>?
                                >(
                                  selector: (billingState) {
                                    if (billingState is BillingHistorySuccess) {
                                      return billingState.billingMap[contract
                                          .contractId];
                                    }
                                    return null;
                                  },
                                  builder: (context, billingHistory) {
                                    return BlocSelector<
                                      GetFilesCubit,
                                      GetFilesState,
                                      List<FileData>?
                                    >(
                                      selector: (filesState) {
                                        if (filesState is GetFilesSuccess) {
                                          return filesState.files;
                                        }
                                        return null;
                                      },
                                      builder: (context, fileData) {
                                        return BillingCard(
                                          contractId: contract.contractId,
                                          contractName:
                                              contract.contractTaskName,
                                          billingData: billingHistory ?? [],
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                          BlocSelector<
                            ContractsCubit,
                            ContractsState,
                            RequestStatus
                          >(
                            selector: (s) => s.paginationRequestStatus,
                            builder: (context, paginationStatus) {
                              if (paginationStatus == RequestStatus.loading) {
                                return Padding(
                                  padding: EdgeInsets.all(12.sp),
                                  child:
                                      const CircularProgressIndicator.adaptive(),
                                );
                              }
                              if (paginationStatus == RequestStatus.error) {
                                return AppErrorWidget(
                                  errorMessage: state.paginationErrorMessage,
                                  onRetry: contractsCubit.loadMoreContracts,
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ],
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
