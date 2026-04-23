import 'package:easy_localization/easy_localization.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:maksab/core/enums/report_type.dart';
// import 'package:maksab/features/reports/data/params/balance_sheet_params.dart';
// import 'package:maksab/features/reports/data/params/date_and_currency_params.dart';
// import 'package:maksab/features/reports/data/models/report_period.dart';
// import 'package:maksab/features/reports/data/params/profit_and_loss_params.dart';
// import 'package:maksab/features/reports/data/params/cash_flow_params.dart';
// import 'package:maksab/features/reports/presentation/cubit/reports_cubit.dart';
// import 'package:maksab/features/reports/presentation/helpers/currency.dart';
// import 'package:maksab/features/reports/presentation/widgets/reports_widgets_barrel.dart';
// import 'package:maksab/core/enums/reports/report_level.dart';
// import 'package:maksab/core/enums/reports/basic_report_type.dart';
// import 'package:maksab/core/enums/reports/advanced_report_type.dart';
// import 'package:maksab/core/enums/reports/diagnostic_reports_type.dart';
// import 'package:maksab/core/enums/reports/compare_period_type.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  // ReportType _selectedReport = ReportType.trialBalance;
  // Currency _selectedCurrency = Currency.all.firstWhere(
  //   (c) => c.code == 'SAR',
  //   orElse: () => Currency.all.first,
  // );
  // DateTimeRange _dateRange = ReportPeriod.thisMonth.getRange();
  // ReportPeriod _selectedPeriod = ReportPeriod.thisMonth;

  // // Advanced Analysis State
  // bool _isAdvancedAnalysis = false;
  // ReportLevel _selectedLevel = ReportLevel.basic;
  // Object _selectedAdvancedReport = BasicReportType.verticalBudgetAnalysis;
  // String _selectedDataType = 'Financial Data';
  // String _selectedAnalysisType = 'Detailed Analysis';
  // ComparePeriod _selectedComparePeriod = ComparePeriod.none;
  // String _selectedGroupBy = 'No Grouping';
  // final TextEditingController _additionalDataController =
  //     TextEditingController();
  // final TextEditingController _explanationController = TextEditingController();
  // final ScrollController _scrollController = ScrollController();
  // final GlobalKey _resultsKey = GlobalKey();
  // final GlobalKey _errorKey = GlobalKey();

  // @override
  // void dispose() {
  //   _scrollController.dispose();
  //   _additionalDataController.dispose();
  //   _explanationController.dispose();
  //   super.dispose();
  // }

  // @override
  // void initState() {
  //   super.initState();
  //   context.read<ReportsCubit>().fetchAllReports();
  //   _fetchReport();
  // }

  // void _fetchReport() {
  //   final cubit = context.read<ReportsCubit>();
  //   String from = _dateRange.start.toIso8601String().split('T').first;
  //   String to = _dateRange.end.toIso8601String().split('T').first;

  //   switch (_selectedReport) {
  //     case ReportType.trialBalance:
  //       cubit.fetchTrialBalance(
  //         DateAndCurrencyParams(
  //           fromDate: from,
  //           toDate: to,
  //           currency: _selectedCurrency.code,
  //         ),
  //       );
  //       break;
  //     case ReportType.profitAndLoss:
  //       final adjustedFrom = DateTime(
  //         _dateRange.start.year,
  //         _dateRange.start.month,
  //         1,
  //       );
  //       final adjustedTo = DateTime(
  //         _dateRange.end.year,
  //         _dateRange.end.month + 1,
  //         0,
  //       );

  //       from = adjustedFrom.toIso8601String().split('T').first;
  //       to = adjustedTo.toIso8601String().split('T').first;

  //       cubit.fetchProfitAndLoss(
  //         ProfitAndLossParams(
  //           dateAfter: from,
  //           dateBefore: to,
  //           currency: _selectedCurrency.code,
  //           periodCount: 0,
  //         ),
  //       );
  //       break;
  //     case ReportType.balanceSheet:
  //       final adjustedTo = DateTime(
  //         _dateRange.end.year,
  //         _dateRange.end.month + 1,
  //         0,
  //       );
  //       to = adjustedTo.toIso8601String().split('T').first;

  //       cubit.fetchBalanceSheet(
  //         BalanceSheetParams(
  //           date: to,
  //           currency: _selectedCurrency.code,
  //           periodCount: 0,
  //         ),
  //       );
  //       break;
  //     case ReportType.cashFlow:
  //       final adjustedFrom = DateTime(
  //         _dateRange.start.year,
  //         _dateRange.start.month,
  //         1,
  //       );
  //       final adjustedTo = DateTime(
  //         _dateRange.end.year,
  //         _dateRange.end.month + 1,
  //         0,
  //       );

  //       from = adjustedFrom.toIso8601String().split('T').first;
  //       to = adjustedTo.toIso8601String().split('T').first;

  //       cubit.fetchCashFlow(
  //         CashFlowParams(
  //           dateAfter: from,
  //           dateBefore: to,
  //           currency: _selectedCurrency.code,
  //         ),
  //       );
  //       break;
  //   }
  // }

  // Future<void> _pickDateRange() async {
  //   final picked = await showDateRangePicker(
  //     context: context,
  //     firstDate: DateTime(2000),
  //     lastDate: DateTime.now().add(const Duration(days: 365)),
  //     initialDateRange: _dateRange,
  //     builder: (context, child) {
  //       return child!;
  //     },
  //   );
  //   if (picked != null) {
  //     setState(() {
  //       _dateRange = picked;
  //     });
  //     _fetchReport();
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.reports_title.tr())),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(
            child: Text(
              LocaleKeys.soon.tr(),
              style: const TextStyle(fontSize: 30),
            ),
          ),
        ],
      ),

      //   body: BlocListener<ReportsCubit, ReportsState>(
      //     listener: (context, state) {
      //       if (state is ReportsSuccess) {
      //         final cubit = context.read<ReportsCubit>();
      //         final standardApps = cubit.getAvailableReports(ReportType.values);
      //         if (standardApps.isNotEmpty &&
      //             !standardApps.contains(_selectedReport)) {
      //           setState(() => _selectedReport = standardApps.first);
      //           _fetchReport();
      //         }

      //         final basicApps = cubit.getAvailableReports(BasicReportType.values);
      //         if (basicApps.isNotEmpty &&
      //             !basicApps.contains(_selectedAdvancedReport) &&
      //             _selectedLevel == ReportLevel.basic) {
      //           setState(() => _selectedAdvancedReport = basicApps.first);
      //         }

      //         final advancedApps = cubit.getAvailableReports(
      //           AdvancedReportType.values,
      //         );
      //         if (advancedApps.isNotEmpty &&
      //             !advancedApps.contains(_selectedAdvancedReport) &&
      //             _selectedLevel == ReportLevel.advanced) {
      //           setState(() => _selectedAdvancedReport = advancedApps.first);
      //         }

      //         final diagnosticApps = cubit.getAvailableReports(
      //           DiagnosticReportType.values,
      //         );
      //         if (diagnosticApps.isNotEmpty &&
      //             !diagnosticApps.contains(_selectedAdvancedReport) &&
      //             _selectedLevel == ReportLevel.diagnostic) {
      //           setState(() => _selectedAdvancedReport = diagnosticApps.first);
      //         }
      //       }
      //       if (state is ReportsSmartAnalysisSuccess) {
      //         WidgetsBinding.instance.addPostFrameCallback((_) {
      //           if (_resultsKey.currentContext != null) {
      //             Scrollable.ensureVisible(
      //               _resultsKey.currentContext!,
      //               duration: const Duration(milliseconds: 600),
      //               curve: Curves.easeInOut,
      //             );
      //           }
      //         });
      //       }
      //       if (state is ReportsSmartAnalysisFailure) {
      //         WidgetsBinding.instance.addPostFrameCallback((_) {
      //           if (_errorKey.currentContext != null) {
      //             Scrollable.ensureVisible(
      //               _errorKey.currentContext!,
      //               duration: const Duration(milliseconds: 600),
      //               curve: Curves.easeInOut,
      //             );
      //           }
      //         });
      //       }
      //       if (state is ReportsUsageLimitReached) {
      //         WidgetsBinding.instance.addPostFrameCallback((_) {
      //           showDialog(
      //             context: context,
      //             builder:
      //                 (context) => AlertDialog(
      //                   backgroundColor: Theme.of(context).cardColor,
      //                   shape: RoundedRectangleBorder(
      //                     borderRadius: BorderRadius.circular(16),
      //                   ),
      //                   contentPadding: EdgeInsets.zero,
      //                   content: Column(
      //                     mainAxisSize: MainAxisSize.min,
      //                     children: [
      //                       Container(
      //                         height: 150,
      //                         decoration: BoxDecoration(
      //                           color: Colors.red.withValues(alpha: 0.1),
      //                           borderRadius: const BorderRadius.only(
      //                             topLeft: Radius.circular(16),
      //                             topRight: Radius.circular(16),
      //                           ),
      //                         ),
      //                         child: Center(
      //                           child: Container(
      //                             padding: const EdgeInsets.all(16),
      //                             decoration: const BoxDecoration(
      //                               shape: BoxShape.circle,
      //                               color: Colors.white,
      //                             ),
      //                             child: const Icon(
      //                               Icons.lock_clock,
      //                               size: 48,
      //                               color: Colors.red,
      //                             ),
      //                           ),
      //                         ),
      //                       ),
      //                       const SizedBox(height: 24),
      //                       const Text(
      //                         "Generic Limit Reached",
      //                         style: TextStyle(
      //                           fontSize: 20,
      //                           fontWeight: FontWeight.bold,
      //                         ),
      //                       ),
      //                       const SizedBox(height: 12),
      //                       Padding(
      //                         padding: const EdgeInsets.symmetric(horizontal: 24),
      //                         child: Text(
      //                           state.message,
      //                           textAlign: TextAlign.center,
      //                           style: const TextStyle(color: Colors.grey),
      //                         ),
      //                       ),
      //                       const SizedBox(height: 32),
      //                       Padding(
      //                         padding: const EdgeInsets.symmetric(horizontal: 24),
      //                         child: Row(
      //                           children: [
      //                             Expanded(
      //                               child: ElevatedButton(
      //                                 onPressed: () => Navigator.pop(context),
      //                                 style: ElevatedButton.styleFrom(
      //                                   backgroundColor:
      //                                       Theme.of(context).primaryColor,
      //                                   shape: RoundedRectangleBorder(
      //                                     borderRadius: BorderRadius.circular(12),
      //                                   ),
      //                                   padding: const EdgeInsets.symmetric(
      //                                     vertical: 14,
      //                                   ),
      //                                 ),
      //                                 child: const Text(
      //                                   "OK",
      //                                   style: TextStyle(
      //                                     color: Colors.white,
      //                                     fontWeight: FontWeight.bold,
      //                                   ),
      //                                 ),
      //                               ),
      //                             ),
      //                           ],
      //                         ),
      //                       ),
      //                       const SizedBox(height: 24),
      //                     ],
      //                   ),
      //                 ),
      //           );
      //         });
      //       }
      //     },
      //     child: Column(
      //       children: [
      //         _buildTopControls(),
      //         Expanded(
      //           child:
      //               _isAdvancedAnalysis
      //                   ? SingleChildScrollView(
      //                     controller: _scrollController,
      //                     child: ReportsAdvancedAnalysisSection(
      //                       selectedLevel: _selectedLevel,
      //                       selectedAdvancedReport: _selectedAdvancedReport,
      //                       selectedCurrency: _selectedCurrency,
      //                       selectedDataType: _selectedDataType,
      //                       selectedAnalysisType: _selectedAnalysisType,
      //                       selectedComparePeriod: _selectedComparePeriod,
      //                       selectedGroupBy: _selectedGroupBy,
      //                       additionalDataController: _additionalDataController,
      //                       explanationController: _explanationController,
      //                       dateRange: _dateRange,
      //                       scrollController: _scrollController,
      //                       onResetFilters: () {
      //                         setState(() {
      //                           _selectedDataType = 'Financial Data';
      //                           _selectedAnalysisType = 'Detailed Analysis';
      //                           _selectedComparePeriod = ComparePeriod.none;
      //                           _selectedGroupBy = 'No Grouping';
      //                         });
      //                       },
      //                       onLevelChanged: (level) {
      //                         final cubit = context.read<ReportsCubit>();
      //                         setState(() {
      //                           _selectedLevel = level;
      //                           if (level == ReportLevel.basic) {
      //                             final apps = cubit.getAvailableReports(
      //                               BasicReportType.values,
      //                             );
      //                             _selectedAdvancedReport =
      //                                 apps.isNotEmpty
      //                                     ? apps.first
      //                                     : BasicReportType
      //                                         .verticalBudgetAnalysis;
      //                           } else if (level == ReportLevel.advanced) {
      //                             final apps = cubit.getAvailableReports(
      //                               AdvancedReportType.values,
      //                             );
      //                             _selectedAdvancedReport =
      //                                 apps.isNotEmpty
      //                                     ? apps.first
      //                                     : AdvancedReportType
      //                                         .accountsMovementAnalysis;
      //                           } else {
      //                             final apps = cubit.getAvailableReports(
      //                               DiagnosticReportType.values,
      //                             );
      //                             _selectedAdvancedReport =
      //                                 apps.isNotEmpty
      //                                     ? apps.first
      //                                     : DiagnosticReportType.scenarioAnalysis;
      //                           }
      //                         });
      //                       },
      //                       onReportTypeChanged:
      //                           (type) => setState(
      //                             () => _selectedAdvancedReport = type,
      //                           ),
      //                       onCurrencyChanged:
      //                           (currency) =>
      //                               setState(() => _selectedCurrency = currency),
      //                       onDataTypeChanged:
      //                           (type) =>
      //                               setState(() => _selectedDataType = type),
      //                       onAnalysisTypeChanged:
      //                           (type) =>
      //                               setState(() => _selectedAnalysisType = type),
      //                       onComparePeriodChanged:
      //                           (period) => setState(
      //                             () => _selectedComparePeriod = period,
      //                           ),
      //                       onDateChanged:
      //                           (date) => setState(
      //                             () =>
      //                                 _dateRange = DateTimeRange(
      //                                   start: date.subtract(
      //                                     const Duration(days: 30),
      //                                   ),
      //                                   end: date,
      //                                 ),
      //                           ),
      //                       onGroupByChanged:
      //                           (group) =>
      //                               setState(() => _selectedGroupBy = group),
      //                     ),
      //                   )
      //                   : ReportContentBuilder(
      //                     selectedCurrency: _selectedCurrency,
      //                   ),
      //         ),
      //       ],
      //     ),
      //   ),
      // );
      //}
    );
  }

  // Widget _buildTopControls() {
  //   return ReportsTopControls(
  //     selectedReport: _selectedReport,
  //     isAdvancedAnalysis: _isAdvancedAnalysis,
  //     selectedCurrency: _selectedCurrency,
  //     selectedPeriod: _selectedPeriod,
  //     dateRange: _dateRange,
  //     onToggleAdvanced: () {
  //       setState(() {
  //         _isAdvancedAnalysis = true;
  //       });
  //     },
  //     onToggleBasic: () {
  //       setState(() {
  //         _isAdvancedAnalysis = false;
  //       });
  //     },
  //     onPeriodPickerTap: _showPeriodPicker,
  //     onReportTypePickerTap: _showReportTypePicker,
  //     onCurrencyChanged: (currency) {
  //       setState(() => _selectedCurrency = currency);
  //       _fetchReport();
  //     },
  //   );
  // }
  // void _showReportTypePicker() {
  //   showModalBottomSheet(
  //     context: context,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  //     ),
  //     builder: (context) {
  //       return ReportTypePickerSheet(
  //         selectedReport: _selectedReport,
  //         onReportSelected: (type) {
  //           setState(() => _selectedReport = type);
  //           _fetchReport();
  //         },
  //       );
  //     },
  //   );
  // }
  //   void _showPeriodPicker() {
  //     showModalBottomSheet(
  //       context: context,
  //       builder: (context) {
  //         return ReportPeriodPickerSheet(
  //           selectedPeriod: _selectedPeriod,
  //           onPeriodSelected: (period) {
  //             setState(() {
  //               _selectedPeriod = period;
  //               if (period != ReportPeriod.custom) {
  //                 _dateRange = period.getRange();
  //               }
  //             });
  //             if (period != ReportPeriod.custom) {
  //               _fetchReport();
  //             } else {
  //               _pickDateRange();
  //             }
  //           },
  //         );
  //       },
  //     );
  //   }
  // }
}
