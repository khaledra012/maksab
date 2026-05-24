import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:maksab/core/constant/values/text_styles.dart';
import 'package:maksab/core/util/request_status.dart';
import 'package:maksab/features/included_service/data/models/contract_response.dart';
import 'package:maksab/features/included_service/presentation/cubit/get_contract/get_contracts_cubit.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';

class ContractSelectorWidget extends StatelessWidget {
  final int? selectedContractId;
  final VoidCallback onTap;

  const ContractSelectorWidget({
    super.key,
    required this.selectedContractId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ContractsCubit, ContractsState>(
      builder: (context, state) {
        final selectedContract = state.contracts.firstWhere(
          (c) => c.contractId == selectedContractId,
          orElse:
              () =>
                  state.contracts.isNotEmpty
                      ? state.contracts.first
                      : ContractResult(
                        contractId: -1,
                        contractNumber: 0,
                        contractTaskName: 'Select Contract',
                        totalRecords: 0,
                        totalCompleted: 0,
                        package: null,
                        contractSubPackage: [],
                      ),
        );

        if (state.contracts.isEmpty &&
            state.allRequestStatus == RequestStatus.loading) {
          return const SizedBox.shrink();
        }

        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border(
              bottom: BorderSide(
                color: Theme.of(
                  context,
                ).iconTheme.color!.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  FaIcon(
                    FontAwesomeIcons.fileContract,
                    size: 16.sp,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          LocaleKeys.contract.tr(),
                          style: TextStyles.regular12.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          selectedContract.contractId != -1
                              ? selectedContract.contractTaskName
                              : LocaleKeys.select_contract.tr(),
                          style: TextStyles.bold14.copyWith(
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
