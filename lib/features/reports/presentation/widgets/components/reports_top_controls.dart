import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tadween/core/enums/report_type.dart';
import 'package:tadween/features/reports/data/models/report_period.dart';
import 'package:tadween/features/reports/presentation/helpers/currency.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class ReportsTopControls extends StatelessWidget {
  final ReportType selectedReport;
  final bool isAdvancedAnalysis;
  final Currency selectedCurrency;
  final ReportPeriod selectedPeriod;
  final DateTimeRange dateRange;
  final VoidCallback onToggleAdvanced;
  final VoidCallback onToggleBasic;
  final VoidCallback onPeriodPickerTap;
  final VoidCallback onReportTypePickerTap;
  final Function(Currency) onCurrencyChanged;

  const ReportsTopControls({
    super.key,
    required this.selectedReport,
    required this.isAdvancedAnalysis,
    required this.selectedCurrency,
    required this.selectedPeriod,
    required this.dateRange,
    required this.onToggleAdvanced,
    required this.onToggleBasic,
    required this.onPeriodPickerTap,
    required this.onReportTypePickerTap,
    required this.onCurrencyChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildSelectorButton(
                  context,
                  icon: Icons.checklist,
                  label: selectedReport.label,
                  color:
                      !isAdvancedAnalysis
                          ? Colors.deepPurple[50]!
                          : Colors.grey[100]!,
                  textColor:
                      !isAdvancedAnalysis ? Colors.deepPurple : Colors.grey,
                  onTap: () {
                    onToggleBasic();
                    onReportTypePickerTap();
                  },
                ),
                const SizedBox(width: 12),
                _buildSelectorButton(
                  context,
                  icon: Icons.settings,
                  label: LocaleKeys.reports_advanced_analysis.tr(),
                  color:
                      isAdvancedAnalysis
                          ? Theme.of(context).primaryColor
                          : Theme.of(
                            context,
                          ).primaryColor.withValues(alpha: 0.1),
                  textColor:
                      isAdvancedAnalysis
                          ? Colors.white
                          : Theme.of(context).primaryColor,
                  iconColor:
                      isAdvancedAnalysis
                          ? Colors.white
                          : Theme.of(context).primaryColor,
                  onTap: onToggleAdvanced,
                ),
              ],
            ),
          ),
          if (!isAdvancedAnalysis) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        spacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<Currency>(
                                dropdownColor:
                                    Theme.of(context).colorScheme.surface,
                                value: selectedCurrency,
                                isDense: true,
                                icon: const Icon(
                                  Icons.keyboard_arrow_down,
                                  size: 16,
                                ),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                                items:
                                    Currency.all
                                        .map(
                                          (c) => DropdownMenuItem(
                                            value: c,
                                            child: Text(
                                              c.code,
                                              style: TextStyle(
                                                color:
                                                    Theme.of(
                                                      context,
                                                    ).colorScheme.onSurface,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                onChanged: (Currency? val) {
                                  if (val != null) {
                                    onCurrencyChanged(val);
                                  }
                                },
                              ),
                            ),
                          ),
                          _buildSelectorButton(
                            context,
                            icon: Icons.calendar_today_rounded,
                            label: selectedPeriod.label,
                            color: Colors.teal[50]!,
                            textColor: Colors.teal,
                            onTap: onPeriodPickerTap,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        selectedReport.label,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${LocaleKeys.reports_general_monthly_report.tr()} • ${DateFormat('MMM yyyy', context.locale.toString()).format(dateRange.end)}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSelectorButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required Color textColor,
    Color? iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor ?? textColor, size: 20),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: iconColor ?? textColor,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
