import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:tadween/core/constant/values/text_styles.dart';
import 'package:tadween/core/util/request_status.dart';
import 'package:tadween/core/widgets/spinner_loading.dart';
import 'package:tadween/features/included_service/presentation/cubit/get_contract/get_contracts_cubit.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class ContractsBottomSheet extends StatelessWidget {
  final BuildContext parentContext;
  final int? selectedContractId;
  final Function(int) onContractSelected;

  const ContractsBottomSheet({
    super.key,
    required this.parentContext,
    required this.selectedContractId,
    required this.onContractSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.symmetric(vertical: 8.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Text(
              LocaleKeys.select_contract.tr(),
              style: TextStyles.bold18,
            ),
          ),
          Expanded(
            child: BlocProvider.value(
              value: parentContext.read<ContractsCubit>(),
              child: BlocBuilder<ContractsCubit, ContractsState>(
                builder: (context, state) {
                  if (state.allRequestStatus == RequestStatus.loading &&
                      state.contracts.isEmpty) {
                    return const Center(child: SpinnerLoading());
                  }

                  return NotificationListener<ScrollNotification>(
                    onNotification: (scrollInfo) {
                      if (scrollInfo.metrics.pixels >=
                          scrollInfo.metrics.maxScrollExtent - 100) {
                        parentContext
                            .read<ContractsCubit>()
                            .loadMoreContracts();
                      }
                      return false;
                    },
                    child: ListView.separated(
                      controller:
                          parentContext.read<ContractsCubit>().scrollController,
                      padding: EdgeInsets.all(16.w),
                      itemCount:
                          state.contracts.length +
                          (state.paginationRequestStatus ==
                                  RequestStatus.loading
                              ? 1
                              : 0),
                      separatorBuilder: (_, _) => SizedBox(height: 12.h),
                      itemBuilder: (context, index) {
                        if (index == state.contracts.length) {
                          return const Center(
                            child: CircularProgressIndicator.adaptive(),
                          );
                        }

                        final contract = state.contracts[index];
                        final isSelected =
                            contract.contractId == selectedContractId;
                        return InkWell(
                          onTap: () {
                            onContractSelected(contract.contractId);
                            Navigator.pop(context);
                          },
                          borderRadius: BorderRadius.circular(12.r),
                          child: Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color:
                                  isSelected
                                      ? Theme.of(context)
                                          .colorScheme
                                          .primaryContainer
                                          .withValues(alpha: 0.3)
                                      : Theme.of(context)
                                          .colorScheme
                                          .surfaceContainerHighest
                                          .withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color:
                                    isSelected
                                        ? Theme.of(context).colorScheme.primary
                                        : Colors.transparent,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8.w),
                                  decoration: BoxDecoration(
                                    color:
                                        Theme.of(context).colorScheme.surface,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    FontAwesomeIcons.fileContract,
                                    size: 16.sp,
                                    color:
                                        isSelected
                                            ? Theme.of(
                                              context,
                                            ).colorScheme.primary
                                            : Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Text(
                                    contract.contractTaskName,
                                    style:
                                        isSelected
                                            ? TextStyles.bold14.copyWith(
                                              color:
                                                  Theme.of(
                                                    context,
                                                  ).colorScheme.primary,
                                            )
                                            : TextStyles.regular14,
                                  ),
                                ),
                                if (isSelected)
                                  Icon(
                                    Icons.check_circle,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    size: 20.sp,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
