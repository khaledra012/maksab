// ignore_for_file: unnecessary_import

import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:tadween/core/enums/reports/advanced_report_type.dart';
import 'package:tadween/core/enums/reports/basic_report_type.dart';
import 'package:tadween/core/enums/reports/compare_period_type.dart';
import 'package:tadween/core/enums/reports/diagnostic_reports_type.dart';
import 'package:tadween/core/enums/reports/report_level.dart';
import 'package:tadween/features/reports/presentation/helpers/currency.dart';
import 'package:tadween/features/reports/presentation/widgets/components/advanced_analysis/additional_info_section.dart';
import 'package:tadween/features/reports/presentation/widgets/components/advanced_analysis/legend_section.dart';
import 'package:tadween/features/reports/presentation/widgets/components/advanced_analysis/settings_section.dart';
import 'package:tadween/features/reports/presentation/widgets/components/advanced_analysis/upload_box.dart';
import 'package:tadween/features/reports/presentation/widgets/components/styled_label_dropdown.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadween/features/reports/presentation/cubit/reports_cubit.dart';

class AdvancedAnalysisView extends StatefulWidget {
  final ReportLevel selectedLevel;
  final Object selectedReportType;
  final Currency selectedCurrency;
  final String selectedDataType;
  final String selectedAnalysisType;
  final ComparePeriod selectedComparePeriod;
  final String selectedGroupBy;
  final TextEditingController additionalDataController;
  final TextEditingController explanationController;
  final DateTime selectedDate;
  final Function(ReportLevel) onLevelChanged;
  final Function(Object) onReportTypeChanged;
  final Function(Currency) onCurrencyChanged;
  final Function(String) onDataTypeChanged;
  final Function(String) onAnalysisTypeChanged;
  final Function(ComparePeriod) onComparePeriodChanged;
  final Function(DateTime) onDateChanged;
  final Function(String) onGroupByChanged;
  final VoidCallback onResetFilters;
  final VoidCallback onSmartAnalysis;
  final Function(PlatformFile?) onFileChanged;

  const AdvancedAnalysisView({
    super.key,
    required this.selectedLevel,
    required this.selectedReportType,
    required this.selectedCurrency,
    required this.selectedDataType,
    required this.selectedAnalysisType,
    required this.selectedComparePeriod,
    required this.selectedGroupBy,
    required this.additionalDataController,
    required this.explanationController,
    required this.selectedDate,
    required this.onLevelChanged,
    required this.onReportTypeChanged,
    required this.onCurrencyChanged,
    required this.onDataTypeChanged,
    required this.onAnalysisTypeChanged,
    required this.onComparePeriodChanged,
    required this.onDateChanged,
    required this.onGroupByChanged,
    required this.onResetFilters,
    required this.onSmartAnalysis,
    required this.onFileChanged,
  });

  @override
  State<AdvancedAnalysisView> createState() => _AdvancedAnalysisViewState();
}

class _AdvancedAnalysisViewState extends State<AdvancedAnalysisView> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StyledLabelDropdown<ReportLevel>(
            label: LocaleKeys.reports_advanced_level.tr(),
            value: widget.selectedLevel,
            items: ReportLevel.values,
            itemLabel: (l) => l.localizedName,
            onChanged: (val) => val != null ? widget.onLevelChanged(val) : null,
            isLevelPicker: true,
          ),
          const SizedBox(height: 12),
          _buildReportTypeDropdown(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StyledLabelDropdown<DateTime>(
                  label: LocaleKeys.reports_advanced_period.tr(),
                  value: DateTime(
                    widget.selectedDate.year,
                    widget.selectedDate.month,
                  ),
                  items: _generateDynamicPeriods(),
                  itemLabel: (d) => DateFormat('MMMM yyyy').format(d),
                  onChanged: (val) {
                    if (val != null) {
                      widget.onDateChanged(
                        DateTime(
                          val.year,
                          val.month,
                          DateTime.now().day,
                        ).add(const Duration(days: 1)),
                      );
                    }
                  },
                  icon: Icons.calendar_month_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StyledLabelDropdown<Currency>(
                  label: LocaleKeys.reports_advanced_currency.tr(),
                  value: widget.selectedCurrency,
                  items: Currency.all,
                  itemLabel: (c) => c.code,
                  onChanged:
                      (val) =>
                          val != null ? widget.onCurrencyChanged(val) : null,
                  icon: Icons.attach_money,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AdvancedAnalysisSettingsSection(
            selectedDataType: widget.selectedDataType,
            selectedAnalysisType: widget.selectedAnalysisType,
            selectedComparePeriod: widget.selectedComparePeriod,
            selectedGroupBy: widget.selectedGroupBy,
            onDataTypeChanged: widget.onDataTypeChanged,
            onAnalysisTypeChanged: widget.onAnalysisTypeChanged,
            onComparePeriodChanged: widget.onComparePeriodChanged,
            onGroupByChanged: widget.onGroupByChanged,
            initialExpanded: true,
          ),
          AdvancedAnalysisAdditionalInfo(
            additionalDataController: widget.additionalDataController,
            explanationController: widget.explanationController,
          ),
          const SizedBox(height: 16),
          AdvancedAnalysisUploadBox(onFileChanged: widget.onFileChanged),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            // height: 50,
            child: ElevatedButton.icon(
              onPressed: widget.onSmartAnalysis,
              icon: const Icon(Icons.auto_awesome, color: Colors.white),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                shadowColor: Theme.of(
                  context,
                ).primaryColor.withValues(alpha: 0.4),
              ),
              label: Text(LocaleKeys.reports_advanced_analysis.tr()),
            ),
          ),
          const SizedBox(height: 12),
          const AdvancedAnalysisLegend(),
        ],
      ),
    );
  }

  List<DateTime> _generateDynamicPeriods() {
    final now = DateTime.now();
    final List<DateTime> periods = [];
    // Current year, previous year, and next year
    for (int year = now.year + 1; year >= now.year - 1; year--) {
      for (int month = 12; month >= 1; month--) {
        periods.add(DateTime(year, month));
      }
    }
    return periods;
  }

  Widget _buildReportTypeDropdown() {
    final cubit = context.read<ReportsCubit>();

    if (widget.selectedLevel == ReportLevel.basic) {
      if (widget.selectedReportType is! BasicReportType) {
        return const SizedBox.shrink();
      }
      final available = cubit.getAvailableReports(BasicReportType.values);
      if (available.isEmpty) return const SizedBox.shrink();

      return StyledLabelDropdown<BasicReportType>(
        label: LocaleKeys.reports_advanced_report_type.tr(),
        value: widget.selectedReportType as BasicReportType,
        items: available,
        itemLabel: (t) => t.localizedName,
        onChanged:
            (val) => val != null ? widget.onReportTypeChanged(val) : null,
        isLevelPicker: false,
        icon: Icons.bar_chart,
      );
    } else if (widget.selectedLevel == ReportLevel.advanced) {
      if (widget.selectedReportType is! AdvancedReportType) {
        return const SizedBox.shrink();
      }
      final available = cubit.getAvailableReports(AdvancedReportType.values);
      if (available.isEmpty) return const SizedBox.shrink();

      return StyledLabelDropdown<AdvancedReportType>(
        label: LocaleKeys.reports_advanced_report_type.tr(),
        value: widget.selectedReportType as AdvancedReportType,
        items: available,
        itemLabel: (t) => t.localizedName,
        onChanged:
            (val) => val != null ? widget.onReportTypeChanged(val) : null,
        isLevelPicker: false,
        icon: Icons.show_chart,
      );
    } else {
      if (widget.selectedReportType is! DiagnosticReportType) {
        return const SizedBox.shrink();
      }
      final available = cubit.getAvailableReports(DiagnosticReportType.values);
      if (available.isEmpty) return const SizedBox.shrink();

      return StyledLabelDropdown<DiagnosticReportType>(
        label: LocaleKeys.reports_advanced_report_type.tr(),
        value: widget.selectedReportType as DiagnosticReportType,
        items: available,
        itemLabel: (t) => t.localizedName,
        onChanged:
            (val) => val != null ? widget.onReportTypeChanged(val) : null,
        isLevelPicker: false,
        icon: Icons.pie_chart,
      );
    }
  }
}
