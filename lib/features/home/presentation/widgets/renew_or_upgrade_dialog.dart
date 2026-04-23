// ignore_for_file: deprecated_member_use
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/core/constant/values/text_styles.dart';
import 'package:maksab/core/util/request_status.dart';
import 'package:maksab/core/util/validator.dart';
import 'package:maksab/core/widgets/app_spacer.dart';
import 'package:maksab/core/widgets/cubit_loading_button.dart';
import 'package:maksab/core/widgets/toast.dart';
import 'package:maksab/features/home/data/repositories/home_repository.dart';
import 'package:maksab/features/home/presentation/cubit/renewal_request/renewal_request_cubit.dart';
import 'package:maksab/features/included_service/data/models/contract_response.dart';
import 'package:maksab/features/included_service/presentation/cubit/get_contract/get_contracts_cubit.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';

class RenewOrUpgradeDialog extends StatefulWidget {
  const RenewOrUpgradeDialog({super.key});

  @override
  State<RenewOrUpgradeDialog> createState() => _RenewOrUpgradeDialogState();
}

class _RenewOrUpgradeDialogState extends State<RenewOrUpgradeDialog> {
  final formKey = GlobalKey<FormState>();

  ContractResult? selectedContract;
  int months = 1;
  String actionType = RenewalRequestType.renewal.serverString;

  void _onSubmit(BuildContext context) {
    if (selectedContract == null) {
      showErorrToast(LocaleKeys.select_contract_placeholder.tr());
      return;
    }

    final params = RenewalRequestParams(
      contractId: selectedContract!.contractId.toString(),
      months: months.toString(),
      type:
          actionType == RenewalRequestType.renewal.serverString
              ? RenewalRequestType.renewal
              : RenewalRequestType.upgrade,
    );

    context.read<RenewalRequestCubit>().renewalRequest(
      contractId: params.contractId,
      months: params.months,
      type: params.type,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<RenewalRequestCubit>()),
        BlocProvider(
          create:
              (_) =>
                  sl<ContractsCubit>()
                    ..getContractsFirstTime()
                    ..initScroll(),
        ),
      ],
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(12.sp),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Text(
                      LocaleKeys.renew_or_upgrade.tr(),
                      style: TextStyles.regular20.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const AppSpacer(heightRatio: 1.5),
                  Builder(
                    builder: (context) {
                      return _ContractSelectorField(
                        selectedContract: selectedContract,
                        onTap: () => _showContractsBottomSheet(context),
                      );
                    },
                  ),
                  const AppSpacer(heightRatio: 1.2),
                  _MonthsField(
                    months: months,
                    onChanged:
                        (v) => setState(() => months = int.tryParse(v) ?? 1),
                  ),
                  const AppSpacer(heightRatio: 1.2),
                  _ActionTypeSelector(
                    actionType: actionType,
                    onChanged: (v) => setState(() => actionType = v),
                  ),
                  const AppSpacer(heightRatio: 1.5),
                  BlocConsumer<RenewalRequestCubit, RenewalRequestState>(
                    listener: (context, state) {
                      if (state is RenewalRequestSuccess) {
                        showSucessToast(
                          LocaleKeys.request_sent_successfully.tr(),
                        );
                        Navigator.of(context).pop();
                      } else if (state is RenewalRequestFailure) {
                        showErorrToast(state.message);
                      }
                    },
                    builder: (context, state) {
                      return CubitLoadingButton<
                        RenewalRequestCubit,
                        RenewalRequestState,
                        RenewalRequestLoading
                      >(
                        title: LocaleKeys.send.tr(),
                        onTap: () {
                          if (formKey.currentState!.validate()) {
                            _onSubmit(context);
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showContractsBottomSheet(BuildContext parentContext) {
    // Provide the EXISTING ContractsCubit to the bottom sheet
    final cubit = parentContext.read<ContractsCubit>();
    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return BlocProvider.value(
          value: cubit,
          child: Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 10.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        LocaleKeys.select_contract.tr(),
                        style: TextStyles.regular18.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: BlocBuilder<ContractsCubit, ContractsState>(
                    builder: (context, state) {
                      if (state.allRequestStatus == RequestStatus.loading) {
                        return const Center(
                          child: CircularProgressIndicator.adaptive(),
                        );
                      } else if (state.allRequestStatus ==
                          RequestStatus.error) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(state.generalErrorMessage),
                              IconButton(
                                icon: const Icon(Icons.refresh),
                                onPressed: () => cubit.getContractsFirstTime(),
                              ),
                            ],
                          ),
                        );
                      }

                      if (state.contracts.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.sentiment_dissatisfied,
                                size: 50,
                                color: Colors.grey[400],
                              ),
                              SizedBox(height: 10.h),
                              Text(
                                LocaleKeys.no_services.tr(),
                                style: TextStyles.regular16,
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.separated(
                        controller: cubit.scrollController,
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        itemCount:
                            state.contracts.length +
                            (state.paginationRequestStatus ==
                                    RequestStatus.loading
                                ? 1
                                : 0),
                        separatorBuilder: (_, _) => const Divider(),
                        itemBuilder: (context, index) {
                          if (index >= state.contracts.length) {
                            return const Center(
                              child: CircularProgressIndicator.adaptive(),
                            );
                          }
                          final contract = state.contracts[index];
                          final isSelected =
                              selectedContract?.contractId ==
                              contract.contractId;
                          return ListTile(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 4.h,
                            ),
                            leading: CircleAvatar(
                              backgroundColor:
                                  isSelected
                                      ? Theme.of(context).primaryColor
                                      : Theme.of(
                                        context,
                                      ).primaryColor.withOpacity(0.1),
                              child: Icon(
                                Icons.description,
                                color:
                                    isSelected
                                        ? Colors.grey
                                        : Theme.of(context).primaryColor,
                              ),
                            ),
                            title: Text(
                              contract.contractTaskName,
                              style: TextStyles.regular16.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            trailing:
                                isSelected
                                    ? const Icon(Icons.check_circle)
                                    : null,
                            onTap: () {
                              setState(() {
                                selectedContract = contract;
                              });
                              appNavigator.pop();
                            },
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            selected: isSelected,
                            selectedTileColor: Theme.of(
                              context,
                            ).primaryColor.withOpacity(0.05),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ContractSelectorField extends StatelessWidget {
  final ContractResult? selectedContract;
  final VoidCallback onTap;

  const _ContractSelectorField({
    required this.selectedContract,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(LocaleKeys.select_contract.tr(), style: TextStyles.regular16),
        const AppSpacer(heightRatio: 0.8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.greyDark),
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.article_outlined, size: 24.sp),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (selectedContract != null)
                        Text(
                          LocaleKeys.contract.tr(),
                          style: TextStyles.regular12.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      Text(
                        selectedContract?.contractTaskName ??
                            LocaleKeys.select_contract_placeholder.tr(),
                        style:
                            selectedContract == null
                                ? TextStyles.regular16.copyWith(
                                  color: Colors.grey.shade500,
                                )
                                : TextStyles.regular16.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Colors.grey.shade600,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MonthsField extends StatelessWidget {
  final int months;
  final ValueChanged<String> onChanged;

  const _MonthsField({required this.months, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(LocaleKeys.select_month.tr(), style: TextStyles.regular16),
        const AppSpacer(heightRatio: 0.5),
        TextFormField(
          initialValue: months.toString(),
          keyboardType: TextInputType.number,
          onChanged: onChanged,
          validator: Validator.defaultValidator,
          decoration: InputDecoration(
            hintText: LocaleKeys.number_of_months.tr(),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionTypeSelector extends StatelessWidget {
  final String actionType;
  final ValueChanged<String> onChanged;

  const _ActionTypeSelector({
    required this.actionType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(LocaleKeys.select_type.tr(), style: TextStyles.regular16),
        const AppSpacer(heightRatio: 0.5),
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Radio<String>(
                    value: RenewalRequestType.renewal.serverString,
                    groupValue: actionType,
                    onChanged: (v) => onChanged(v!),
                  ),
                  Text(LocaleKeys.renew.tr(), style: TextStyles.regular16),
                ],
              ),
            ),
            Expanded(
              child: Row(
                children: [
                  Radio<String>(
                    value: RenewalRequestType.upgrade.serverString,
                    groupValue: actionType,
                    onChanged: (v) => onChanged(v!),
                  ),
                  Text(LocaleKeys.upgrade.tr(), style: TextStyles.regular16),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
