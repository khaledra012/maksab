import 'package:maksab/core/widgets/app_error_widget.dart';
import 'package:maksab/core/widgets/spinner_loading.dart';
import 'package:maksab/features/billing/data/models/billing_response.dart';
import 'package:maksab/features/billing/presentation/cubit/billing_history/billing_history_cubit.dart';
import 'package:maksab/features/billing/data/models/sub_package_history_response.dart';
import 'package:maksab/features/included_service/data/models/contract_response.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maksab/core/constant/values/colors.dart';
import 'package:maksab/core/constant/values/text_styles.dart';

class IncludedServiceCard extends StatefulWidget {
  final ContractResult contract;
  final bool initiallyExpanded;

  const IncludedServiceCard({
    super.key,
    required this.contract,
    this.initiallyExpanded = false,
  });

  @override
  State<IncludedServiceCard> createState() => _IncludedServiceCardState();
}

class _IncludedServiceCardState extends State<IncludedServiceCard>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final primary = colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: primary.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // ── Collapsed Header ──────────────────────────────────────────
          BlocBuilder<BillingHistoryCubit, BillingHistoryState>(
            builder: (context, billingState) {
              final recordsList =
                  billingState is BillingHistorySuccess
                      ? billingState.billingMap[widget.contract.contractId] ??
                          []
                      : <BillingData>[];
              // Use dynamic count if data exists, otherwise fallback to static count from contract
              final recordsCount =
                  recordsList.isNotEmpty
                      ? recordsList.length
                      : widget.contract.totalRecords;

              return _ContractHeader(
                contract: widget.contract,
                dynamicRecordsCount: recordsCount ?? 0,
                isExpanded: _expanded,
                onToggle: () {
                  setState(() => _expanded = !_expanded);
                  if (_expanded) {
                    context.read<BillingHistoryCubit>().getBillingHistory(
                      widget.contract.contractId,
                    );
                  }
                },
              );
            },
          ),
          // ── Expanded Body ─────────────────────────────────────────────
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState:
                _expanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: _ContractExpandedBody(
              contract: widget.contract,
              tabController: _tabController,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Contract Header ──────────────────────────────────────────────────────────

class _ContractHeader extends StatelessWidget {
  final ContractResult contract;
  final int dynamicRecordsCount;
  final bool isExpanded;
  final VoidCallback onToggle;

  const _ContractHeader({
    required this.contract,
    required this.dynamicRecordsCount,
    required this.isExpanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return InkWell(
      onTap: onToggle,
      child: Container(
        padding: EdgeInsets.all(14.sp),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [primary, primary.withValues(alpha: 0.85)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            // Contract icon
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                Icons.description_outlined,
                color: Colors.white,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 12.w),
            // Contract name + number
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contract.contractTaskName,
                    style: TextStyles.bold16.copyWith(color: Colors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (contract.package != null) ...[
                    SizedBox(height: 5.h),
                    _MainPackageBadge(),
                  ],
                ],
              ),
            ),
            SizedBox(width: 8.w),
            // Records + Completed boxes
            Row(
              children: [
                _HeaderStatBox(
                  count: dynamicRecordsCount,
                  label: LocaleKeys.records.tr(),
                ),
                SizedBox(width: 6.w),
                _HeaderStatBox(
                  count: contract.totalCompleted ?? 0,
                  label: LocaleKeys.completed.tr(),
                ),
              ],
            ),
            SizedBox(width: 8.w),
            AnimatedRotation(
              turns: isExpanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 250),
              child: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MainPackageBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.white30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.track_changes, color: Colors.white, size: 11.sp),
          SizedBox(width: 4.w),
          Flexible(
            child: Text(
              LocaleKeys.includes_main_package.tr().toUpperCase(),
              style: TextStyles.bold10.copyWith(color: Colors.white),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderStatBox extends StatelessWidget {
  final int count;
  final String label;
  const _HeaderStatBox({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyles.bold16.copyWith(color: Colors.white),
          ),
          Text(
            label,
            style: TextStyles.regular10.copyWith(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

// ─── Expanded Body ────────────────────────────────────────────────────────────

class _ContractExpandedBody extends StatelessWidget {
  final ContractResult contract;
  final TabController tabController;

  const _ContractExpandedBody({
    required this.contract,
    required this.tabController,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final primary = colorScheme.primary;

    return BlocBuilder<BillingHistoryCubit, BillingHistoryState>(
      builder: (context, billingState) {
        final recordsList =
            billingState is BillingHistorySuccess
                ? billingState.billingMap[contract.contractId] ?? []
                : <BillingData>[];
        final recordsCount = recordsList.length;

        return Column(
          children: [
            // Tab Bar
            Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: primary.withValues(alpha: 0.15)),
                ),
              ),
              child: TabBar(
                controller: tabController,
                labelStyle: TextStyles.semiBold12,
                unselectedLabelStyle: TextStyles.regular12,
                labelColor: primary,
                unselectedLabelColor: colorScheme.onSurface.withValues(
                  alpha: 0.5,
                ),
                indicatorColor: primary,
                indicatorSize: TabBarIndicatorSize.tab,
                tabs: [
                  Tab(
                    icon: Icon(Icons.star_rounded, size: 14.sp),
                    text: LocaleKeys.main_package.tr(),
                    iconMargin: EdgeInsets.only(bottom: 2.h),
                  ),
                  Tab(
                    icon: Icon(Icons.calendar_today_outlined, size: 14.sp),
                    text: '${LocaleKeys.records.tr()} ($recordsCount)',
                    iconMargin: EdgeInsets.only(bottom: 2.h),
                  ),
                  Tab(
                    icon: Icon(Icons.bar_chart_rounded, size: 14.sp),
                    text: LocaleKeys.statistics.tr(),
                    iconMargin: EdgeInsets.only(bottom: 2.h),
                  ),
                ],
              ),
            ),

            // Tab Views — use IntrinsicHeight with limited content
            SizedBox(
              height: 220.h,
              child: TabBarView(
                controller: tabController,
                children: [
                  _MainPackageTab(package: contract.package),
                  _RecordsTab(contractId: contract.contractId),
                  _StatisticsTab(
                    contract: contract,
                    dynamicRecordsCount: recordsCount,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─── Tab 1: Main Package ──────────────────────────────────────────────────────

class _MainPackageTab extends StatelessWidget {
  final Package? package;
  const _MainPackageTab({required this.package});

  @override
  Widget build(BuildContext context) {
    if (package == null) {
      return Center(
        child: Text(
          LocaleKeys.no_services.tr(),
          style: TextStyles.regular14.copyWith(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      );
    }

    final pkg = package!;
    final colorScheme = Theme.of(context).colorScheme;
    final statusColor = _statusColor(pkg.status);

    return SingleChildScrollView(
      padding: EdgeInsets.all(14.sp),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.orange.withValues(alpha: 0.4)),
        ),
        padding: EdgeInsets.all(14.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Package name + status
            Row(
              children: [
                Container(
                  width: 36.w,
                  height: 36.w,
                  decoration: BoxDecoration(
                    color: AppColors.orange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(
                    Icons.star_rounded,
                    color: AppColors.orange,
                    size: 18.sp,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(pkg.packageName, style: TextStyles.bold16),
                      SizedBox(height: 2.h),
                      Text(
                        LocaleKeys.the_main_package_of_the_contract.tr(),
                        style: TextStyles.regular12.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
                _StatusBadge(status: pkg.status),
              ],
            ),
            SizedBox(height: 20.h),
            // Status + End Date row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoLabel(
                        icon: Icons.info_outline,
                        text: LocaleKeys.subscription_active.tr(),
                      ),
                      SizedBox(height: 8.h),
                      // Progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4.r),
                        child: LinearProgressIndicator(
                          value: pkg.progressPercent ?? 0,
                          backgroundColor: colorScheme.onSurface.withValues(
                            alpha: 0.1,
                          ),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            statusColor,
                          ),
                          minHeight: 8.h,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '0%',
                            style: TextStyles.regular10.copyWith(
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                          Text(
                            '100%',
                            style: TextStyles.regular10.copyWith(
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _InfoLabel(
                        icon: Icons.calendar_month_outlined,
                        text: LocaleKeys.end_date.tr(),
                      ),
                      SizedBox(height: 8.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.info.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  pkg.isPending
                                      ? LocaleKeys.pending.tr()
                                      : pkg.isExpired
                                      ? LocaleKeys.expired.tr()
                                      : LocaleKeys.active.tr(),
                                  style: TextStyles.bold12.copyWith(
                                    color: AppColors.white,
                                  ),
                                ),
                                const Spacer(),
                                _StatusBadge(status: pkg.status, small: true),
                              ],
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              pkg.endDate != null
                                  ? DateFormat(
                                    'd MMM yyyy',
                                  ).format(pkg.endDate!)
                                  : LocaleKeys.end_date_not_specified.tr(),
                              style: TextStyles.regular12.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Tab 2: Records ───────────────────────────────────────────────────────────

class _RecordsTab extends StatelessWidget {
  final int contractId;
  const _RecordsTab({required this.contractId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BillingHistoryCubit, BillingHistoryState>(
      builder: (context, state) {
        if (state is BillingHistoryLoading) {
          return const Center(child: SpinnerLoading());
        }

        if (state is BillingHistoryError) {
          return Center(
            child: AppErrorWidget(
              errorMessage: state.message,
              onRetry: () {
                context.read<BillingHistoryCubit>().getBillingHistory(
                  contractId,
                );
              },
            ),
          );
        }

        final records =
            state is BillingHistorySuccess
                ? state.billingMap[contractId] ?? []
                : <BillingData>[];

        if (records.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 32.sp,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.3),
                ),
                SizedBox(height: 8.h),
                Text(
                  LocaleKeys.no_records.tr(),
                  style: TextStyles.regular14.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: EdgeInsets.all(14.sp),
          itemCount: records.length,
          separatorBuilder: (context, index) => SizedBox(height: 10.h),
          itemBuilder: (context, index) {
            final record = records[index];
            return _RecordItem(record: record);
          },
        );
      },
    );
  }
}

class _RecordItem extends StatefulWidget {
  final BillingData record;
  const _RecordItem({required this.record});

  @override
  State<_RecordItem> createState() => _RecordItemState();
}

class _RecordItemState extends State<_RecordItem> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final primary = colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () {
              setState(() => _isExpanded = !_isExpanded);
              if (_isExpanded) {
                context.read<BillingHistoryCubit>().getSubPackageHistory(
                  widget.record.historyId.toInt(),
                );
              }
            },
            borderRadius: BorderRadius.circular(12.r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              child: Row(
                children: [
                  // Calendar Icon
                  Container(
                    width: 34.w,
                    height: 34.w,
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      Icons.calendar_month_outlined,
                      color: primary,
                      size: 18.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  // History Date
                  Expanded(
                    child: Text(
                      DateFormat(
                        'd MMMM yyyy',
                      ).format(widget.record.historyDate),
                      style: TextStyles.bold14.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                  // Sub-packages badge/button
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          LocaleKeys.sub_packages.tr().toUpperCase(),
                          style: TextStyles.bold10.copyWith(color: primary),
                        ),
                        SizedBox(width: 4.w),
                        AnimatedRotation(
                          turns: _isExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 16.sp,
                            color: primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded)
            BlocBuilder<BillingHistoryCubit, BillingHistoryState>(
              builder: (context, state) {
                if (state is BillingHistorySuccess) {
                  final subPackages =
                      state.subPackageHistoryMap[widget.record.historyId
                          .toInt()];
                  if (subPackages == null) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: const SpinnerLoading(),
                    );
                  }
                  return _SubPackageHistoryList(subPackages: subPackages);
                }
                return const SizedBox.shrink();
              },
            ),
        ],
      ),
    );
  }
}

class _SubPackageHistoryList extends StatelessWidget {
  final List<SubPackageHistoryData> subPackages;
  const _SubPackageHistoryList({required this.subPackages});

  @override
  Widget build(BuildContext context) {
    if (subPackages.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(bottom: 16.h),
        child: Text(
          LocaleKeys.no_records.tr(),
          style: TextStyles.regular12.copyWith(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          child: Text(
            '${LocaleKeys.sub_packages.tr()} (${subPackages.length})',
            style: TextStyles.regular12.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
        SizedBox(height: 10.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.fromLTRB(14.w, 0, 14.w, 14.h),
          child: Row(
            children:
                subPackages
                    .map((sp) => _SubPackageHistoryCard(data: sp))
                    .toList(),
          ),
        ),
      ],
    );
  }
}

class _SubPackageHistoryCard extends StatelessWidget {
  final SubPackageHistoryData data;
  const _SubPackageHistoryCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isExpired = data.isExpired;
    final statusColor = isExpired ? AppColors.red : AppColors.orange;

    return Container(
      width: 250.w,
      margin: EdgeInsets.only(right: 12.w),
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: colorScheme.onSurface.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.onSurface.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Dot + Name + Badge
          Row(
            children: [
              Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  data.service.serviceName,
                  style: TextStyles.bold14,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isExpired)
                      Icon(
                        Icons.access_time_rounded,
                        size: 10.sp,
                        color: statusColor,
                      ),
                    if (!isExpired)
                      Icon(
                        Icons.hourglass_empty_rounded,
                        size: 10.sp,
                        color: statusColor,
                      ),
                    SizedBox(width: 3.w),
                    Text(
                      data.statusLabel.toUpperCase(),
                      style: TextStyles.bold10.copyWith(color: statusColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          // End Date Box
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  size: 14.sp,
                  color: colorScheme.onSurface.withValues(alpha: 0.4),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    data.endDate != null
                        ? '${LocaleKeys.end_date.tr()}: ${DateFormat('d MMMM yyyy').format(data.endDate!)}'
                        : LocaleKeys.pending.tr(),
                    style: TextStyles.regular12.copyWith(
                      color:
                          isExpired
                              ? statusColor
                              : colorScheme.primary.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                if (isExpired)
                  Icon(
                    Icons.warning_amber_rounded,
                    size: 14.sp,
                    color: AppColors.orange,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Tab 3: Statistics ────────────────────────────────────────────────────────

class _StatisticsTab extends StatelessWidget {
  final ContractResult contract;
  final int? dynamicRecordsCount;
  const _StatisticsTab({required this.contract, this.dynamicRecordsCount});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // Use dynamic count from BillingHistoryCubit if available,
    // otherwise fallback to totalRecords, then to sub-package list length
    final totalSubsCount =
        dynamicRecordsCount != null && dynamicRecordsCount! > 0
            ? dynamicRecordsCount!
            : (contract.totalRecords ?? contract.contractSubPackage.length);

    // Use contract.totalCompleted as primary source for 'Completed'
    final completedCount =
        contract.totalCompleted ??
        contract.contractSubPackage.where((s) => s.isCompleted).length;

    // If we have sub-packages, use the list to count pending.
    // Otherwise calculate from totals.
    final pendingCount =
        contract.contractSubPackage.isNotEmpty
            ? contract.contractSubPackage.where((s) => s.isPending).length
            : (totalSubsCount - completedCount).clamp(0, totalSubsCount);

    final hasMain = contract.package != null ? 1 : 0;

    return SingleChildScrollView(
      padding: EdgeInsets.all(14.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bar_chart_rounded, color: colorScheme.primary),
              SizedBox(width: 8.w),
              Text(LocaleKeys.statistics.tr(), style: TextStyles.bold16),
            ],
          ),
          SizedBox(height: 14.h),
          // 4 stat tiles
          Row(
            children: [
              _StatTile(
                icon: Icons.track_changes,
                iconColor: colorScheme.primary,
                count: hasMain,
                label: LocaleKeys.main_package.tr(),
              ),
              SizedBox(width: 8.w),
              _StatTile(
                icon: Icons.list_alt_rounded,
                iconColor: AppColors.info,
                count: totalSubsCount,
                label: LocaleKeys.records.tr(),
              ),
              SizedBox(width: 8.w),
              _StatTile(
                icon: Icons.check_box_outlined,
                iconColor: AppColors.success,
                count: completedCount,
                label: LocaleKeys.completed.tr(),
              ),
              SizedBox(width: 8.w),
              _StatTile(
                icon: Icons.hourglass_empty_rounded,
                iconColor: AppColors.orange,
                count: pendingCount,
                label: LocaleKeys.pending.tr(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final int count;
  final String label;

  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.count,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.1),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 36.w,
              height: 36.w,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 18.sp),
            ),
            SizedBox(height: 8.h),
            Text('$count', style: TextStyles.bold18.copyWith(color: iconColor)),
            SizedBox(height: 2.h),
            Text(
              label,
              style: TextStyles.regular10.copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.55),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Status Badge ─────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final String status;
  final bool small;
  const _StatusBadge({required this.status, this.small = false});

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(status);
    final label = _statusLabel(status, context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6.w : 10.w,
        vertical: small ? 2.h : 4.h,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _statusIcon(status),
            size: small ? 9.sp : 11.sp,
            color: Colors.white,
          ),
          SizedBox(width: 3.w),
          Text(
            label.toUpperCase(),
            style: (small ? TextStyles.bold8 : TextStyles.bold10).copyWith(
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helpers ──────────────────────────────────────────────────────────────────

class _InfoLabel extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoLabel({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 12.sp,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
        ),
        SizedBox(width: 4.w),
        Text(
          text,
          style: TextStyles.regular12.copyWith(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}

Color _statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'completed':
    case 'active':
      return AppColors.success;
    case 'expired':
      return AppColors.red;
    case 'pending':
    default:
      return AppColors.orange;
  }
}

IconData _statusIcon(String status) {
  switch (status.toLowerCase()) {
    case 'completed':
      return Icons.check_circle;
    case 'active':
      return Icons.circle;
    case 'expired':
      return Icons.cancel;
    case 'pending':
    default:
      return Icons.hourglass_empty_rounded;
  }
}

String _statusLabel(String status, BuildContext context) {
  switch (status.toLowerCase()) {
    case 'completed':
      return LocaleKeys.completed.tr();
    case 'active':
      return LocaleKeys.active.tr();
    case 'expired':
      return LocaleKeys.expired.tr();
    case 'pending':
    default:
      return LocaleKeys.pending.tr();
  }
}
