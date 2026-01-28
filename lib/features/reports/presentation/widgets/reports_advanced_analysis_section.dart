import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadween/core/enums/reports/compare_period_type.dart';
import 'package:tadween/core/enums/reports/report_level.dart';
import 'package:tadween/features/reports/data/params/date_and_currency_params.dart';
import 'package:tadween/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:tadween/features/reports/presentation/helpers/currency.dart';
import 'package:tadween/features/reports/presentation/widgets/advanced_analysis_view.dart';
import 'package:tadween/features/reports/presentation/widgets/components/smart_analysis_feedback.dart';

class ReportsAdvancedAnalysisSection extends StatefulWidget {
  final ReportLevel selectedLevel;
  final Object selectedAdvancedReport;
  final Currency selectedCurrency;
  final String selectedDataType;
  final String selectedAnalysisType;
  final ComparePeriod selectedComparePeriod;
  final String selectedGroupBy;
  final TextEditingController additionalDataController;
  final TextEditingController explanationController;
  final DateTimeRange dateRange;
  final ScrollController scrollController;
  final Function(ReportLevel) onLevelChanged;
  final Function(Object) onReportTypeChanged;
  final Function(Currency) onCurrencyChanged;
  final Function(String) onDataTypeChanged;
  final Function(String) onAnalysisTypeChanged;
  final Function(ComparePeriod) onComparePeriodChanged;
  final Function(DateTime) onDateChanged;
  final Function(String) onGroupByChanged;
  final VoidCallback onResetFilters;

  const ReportsAdvancedAnalysisSection({
    super.key,
    required this.selectedLevel,
    required this.selectedAdvancedReport,
    required this.selectedCurrency,
    required this.selectedDataType,
    required this.selectedAnalysisType,
    required this.selectedComparePeriod,
    required this.selectedGroupBy,
    required this.additionalDataController,
    required this.explanationController,
    required this.dateRange,
    required this.scrollController,
    required this.onLevelChanged,
    required this.onReportTypeChanged,
    required this.onCurrencyChanged,
    required this.onDataTypeChanged,
    required this.onAnalysisTypeChanged,
    required this.onComparePeriodChanged,
    required this.onDateChanged,
    required this.onGroupByChanged,
    required this.onResetFilters,
  });

  @override
  State<ReportsAdvancedAnalysisSection> createState() =>
      _ReportsAdvancedAnalysisSectionState();
}

class _ReportsAdvancedAnalysisSectionState
    extends State<ReportsAdvancedAnalysisSection> {
  PlatformFile? _selectedFile;
  final GlobalKey _resultsKey = GlobalKey();
  final GlobalKey _errorKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportsCubit, ReportsState>(
      builder: (context, state) {
        return Column(
          children: [
            AdvancedAnalysisView(
              selectedLevel: widget.selectedLevel,
              selectedReportType: widget.selectedAdvancedReport,
              selectedCurrency: widget.selectedCurrency,
              selectedDataType: widget.selectedDataType,
              selectedAnalysisType: widget.selectedAnalysisType,
              selectedComparePeriod: widget.selectedComparePeriod,
              selectedGroupBy: widget.selectedGroupBy,
              additionalDataController: widget.additionalDataController,
              explanationController: widget.explanationController,
              selectedDate: widget.dateRange.end,
              onLevelChanged: widget.onLevelChanged,
              onReportTypeChanged: widget.onReportTypeChanged,
              onCurrencyChanged: widget.onCurrencyChanged,
              onDataTypeChanged: widget.onDataTypeChanged,
              onAnalysisTypeChanged: widget.onAnalysisTypeChanged,
              onComparePeriodChanged: widget.onComparePeriodChanged,
              onDateChanged: widget.onDateChanged,
              onGroupByChanged: widget.onGroupByChanged,
              onResetFilters: widget.onResetFilters,
              onFileChanged: (file) {
                setState(() {
                  _selectedFile = file;
                });
              },
              onSmartAnalysis: () {
                final cubit = context.read<ReportsCubit>();
                String from =
                    widget.dateRange.start.toIso8601String().split('T').first;
                String to =
                    widget.dateRange.end.toIso8601String().split('T').first;

                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder:
                      (context) => BlocListener<ReportsCubit, ReportsState>(
                        listener: (context, state) {
                          if (state is ReportsSmartAnalysisSuccess ||
                              state is ReportsSmartAnalysisFailure ||
                              state is ReportsUsageLimitReached) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: const SmartAnalysisLoading(),
                      ),
                );

                cubit.performSmartAnalysis(
                  reportType: widget.selectedAdvancedReport,
                  periodCount: widget.selectedComparePeriod.count,
                  languageCode: context.locale.languageCode,
                  baseParams: DateAndCurrencyParams(
                    fromDate: from,
                    toDate: to,
                    currency: widget.selectedCurrency.code,
                  ),
                  excelFile: _selectedFile,
                  quickExplanation: widget.explanationController.text,
                  additionalData: widget.additionalDataController.text,
                  filters: {
                    'Data Type': widget.selectedDataType,
                    'Analysis Type': widget.selectedAnalysisType,
                    'Compare Period': widget.selectedComparePeriod.englishName,
                    'Grouping': widget.selectedGroupBy,
                  },
                );
              },
            ),
            if (state is ReportsSmartAnalysisSuccess)
              SmartAnalysisSuccessWidget(
                key: _resultsKey,
                state: state,
                onBack: () {
                  context.read<ReportsCubit>().fetchAllReports();
                },
              ),
            if (state is ReportsSmartAnalysisFailure)
              SmartAnalysisFailureWidget(key: _errorKey, state: state),
          ],
        );
      },
    );
  }
}
