import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:tadween/core/util/request_status.dart';
import 'package:tadween/core/widgets/app_error_widget.dart';
import 'package:tadween/core/widgets/app_spacer.dart';
import 'package:tadween/core/widgets/spinner_loading.dart';
import 'package:tadween/features/included_service/presentation/cubit/get_contract/get_contracts_cubit.dart';
import 'package:tadween/features/included_service/presentation/widgets/included_service_card.dart';
import 'package:tadween/features/included_service/presentation/widgets/included_service_filter.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/injection_container.dart';

class IncludedServicesScreen extends StatelessWidget {
  const IncludedServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create:
          (context) =>
              sl<ContractsCubit>()
                ..initScroll()
                ..getContractsFirstTime(),
      child: Builder(
        builder: (context) {
          final contractsCubit = context.read<ContractsCubit>();
          return Scaffold(
            appBar: AppBar(title: Text(LocaleKeys.covered_services.tr())),
            body: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8,
              ),
              child: BlocBuilder<ContractsCubit, ContractsState>(
                builder: (context, state) {
                  if (state.allRequestStatus == RequestStatus.loading) {
                    return const Center(child: SpinnerLoading());
                  }
                  if (state.allRequestStatus == RequestStatus.error) {
                    return Center(
                      child: AppErrorWidget(
                        errorMessage: state.generalErrorMessage,
                        onRetry: () {
                          contractsCubit.getContractsFirstTime();
                        },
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
                        const IncludedServiceFilter(),
                        AppSpacer(heightRatio: 0.5),
                        Expanded(
                          child: ListView.builder(
                            controller: contractsCubit.scrollController,
                            itemCount: contracts.length,
                            itemBuilder: (context, index) {
                              final contract = contracts[index];
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: 1.5.h),
                                child: IncludedServiceCard(
                                  contract: contract,
                                  initiallyExpanded: index == 0,
                                ),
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
                  return SizedBox.shrink();
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
