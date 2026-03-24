import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/core/constant/values/text_styles.dart';
import 'package:maksab/core/util/request_status.dart';
import 'package:maksab/core/widgets/app_error_widget.dart';
import 'package:maksab/core/widgets/spinner_loading.dart';
import 'package:maksab/features/billing/presentation/cubit/billing_history/billing_history_cubit.dart';
import 'package:maksab/features/included_service/presentation/cubit/get_contract/get_contracts_cubit.dart';
import 'package:maksab/features/included_service/presentation/widgets/included_service_card.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';

class IncludedServicesScreen extends StatelessWidget {
  const IncludedServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create:
              (context) =>
                  sl<ContractsCubit>()..getContractsFirstTime(fetchAll: true),
        ),
        BlocProvider(create: (context) => sl<BillingHistoryCubit>()),
      ],
      child: Builder(
        builder: (context) {
          final contractsCubit = context.read<ContractsCubit>();
          return Scaffold(
            appBar: AppBar(title: Text(LocaleKeys.included_services.tr())),
            body: BlocBuilder<ContractsCubit, ContractsState>(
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
                  return CustomScrollView(
                    slivers: [
                      // Floating Header Section
                      SliverAppBar(
                        floating: true,
                        snap: true,
                        expandedHeight: 0,
                        toolbarHeight: 0, // We use bottom or flexibleSpace
                        collapsedHeight: 0,
                        automaticallyImplyLeading: false,
                        backgroundColor: Theme.of(context).colorScheme.surface,
                        bottom: PreferredSize(
                          preferredSize: Size.fromHeight(225.h),
                          child: _IncludedServicesHeader(state: state),
                        ),
                      ),
                      // List Section
                      _IncludedServicesSliverList(
                        state: state,
                        cubit: contractsCubit,
                      ),
                      // Bottom padding
                      SliverToBoxAdapter(child: SizedBox(height: 20.h)),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          );
        },
      ),
    );
  }
}

// ─── Header Section ───────────────────────────────────────────────────────────

class _IncludedServicesHeader extends StatelessWidget {
  final ContractsState state;
  const _IncludedServicesHeader({required this.state});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.read<ContractsCubit>();

    return Container(
      color: colorScheme.surface,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title row
          Row(
            children: [
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.inventory_2_outlined,
                  color: colorScheme.primary,
                  size: 22.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.included_services.tr(),
                    style: TextStyles.bold18,
                  ),
                  Text(
                    LocaleKeys.the_main_package_of_the_contract.tr(),
                    style: TextStyles.regular12.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 14.h),
          // Summary stats row
          Row(
            children: [
              _SummaryStatBox(
                count: state.summaryContracts,
                label: LocaleKeys.contracts.tr(),
                color: colorScheme.primary,
              ),
              SizedBox(width: 8.w),
              _SummaryStatBox(
                count: state.summaryMainPackages,
                label: LocaleKeys.main_packages.tr(),
                color: AppColors.info,
              ),
              SizedBox(width: 8.w),
              _SummaryStatBox(
                count: state.summaryActive,
                label: LocaleKeys.active.tr(),
                color: AppColors.success,
              ),
              SizedBox(width: 8.w),
              _SummaryStatBox(
                count: state.summaryExpired,
                label: LocaleKeys.expired.tr(),
                color: AppColors.red,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // Search field
          BlocSelector<ContractsCubit, ContractsState, String>(
            selector: (s) => s.searchQuery,
            builder: (context, searchQuery) {
              return TextField(
                onChanged: cubit.onSearch,
                onTapOutside: (_) {
                  FocusScope.of(context).unfocus();
                },
                decoration: InputDecoration(
                  hintText: LocaleKeys.search_by_contract.tr(),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20.sp,
                    color: colorScheme.onSurface.withValues(alpha: 0.4),
                  ),
                  suffixIcon:
                      searchQuery.isNotEmpty
                          ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            iconSize: 18.sp,
                            onPressed: () => cubit.onSearch(''),
                          )
                          : null,
                  filled: true,
                  fillColor: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.4,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    // borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(
                      color: colorScheme.onSurface.withValues(alpha: 0.2),
                    ),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 4.h),
        ],
      ),
    );
  }
}

class _SummaryStatBox extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  const _SummaryStatBox({
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          border: Border.all(color: color.withValues(alpha: 0.25)),
          borderRadius: BorderRadius.circular(10.r),
          color: color.withValues(alpha: 0.05),
        ),
        child: Column(
          children: [
            Text('$count', style: TextStyles.bold18.copyWith(color: color)),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyles.regular10.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── List Section ─────────────────────────────────────────────────────────────

class _IncludedServicesSliverList extends StatelessWidget {
  final ContractsState state;
  final ContractsCubit cubit;
  const _IncludedServicesSliverList({required this.state, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final contracts = state.filteredContracts;

    if (contracts.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text(
            state.searchQuery.isNotEmpty
                ? LocaleKeys.no_services.tr()
                : LocaleKeys.no_services.tr(),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      sliver: SliverList.builder(
        itemCount: contracts.length,
        itemBuilder: (context, index) {
          final contract = contracts[index];
          return Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: IncludedServiceCard(
              contract: contract,
              initiallyExpanded: false,
            ),
          );
        },
      ),
    );
  }
}
