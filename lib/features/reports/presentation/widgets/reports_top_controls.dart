import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tadween/core/enums/report_type.dart';
import 'package:tadween/features/reports/data/models/report_period.dart';
import 'package:tadween/features/reports/presentation/helpers/currency.dart';
import 'package:tadween/injection_container.dart';

class ReportsTopControls extends StatelessWidget {
  final ReportType selectedReport;
  final Currency selectedCurrency;
  final ReportPeriod selectedPeriod;
  final DateTimeRange dateRange;
  final bool isAdvancedAnalysis;
  final Function(ReportType) onReportChanged;
  final Function(Currency) onCurrencyChanged;
  final Function(ReportPeriod) onPeriodChanged;
  final Function(bool) onAdvancedAnalysisChanged;
  final VoidCallback onFetchReport;
  final VoidCallback onPickDateRange;

  const ReportsTopControls({
    super.key,
    required this.selectedReport,
    required this.selectedCurrency,
    required this.selectedPeriod,
    required this.dateRange,
    required this.isAdvancedAnalysis,
    required this.onReportChanged,
    required this.onCurrencyChanged,
    required this.onPeriodChanged,
    required this.onAdvancedAnalysisChanged,
    required this.onFetchReport,
    required this.onPickDateRange,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _SelectorButton(
                  icon: Icons.checklist,
                  label: selectedReport.label,
                  color:
                      !isAdvancedAnalysis
                          ? theme.primaryColor.withValues(alpha: 0.1)
                          : theme.cardColor,
                  textColor:
                      !isAdvancedAnalysis
                          ? theme.primaryColor
                          : colorScheme.onSurface.withValues(alpha: 0.6),
                  onTap: () {
                    onAdvancedAnalysisChanged(false);
                    _showReportTypePicker(context);
                  },
                ),
                const SizedBox(width: 12),
                _SelectorButton(
                  icon: Icons.settings,
                  label: 'reports.advanced_analysis'.tr(),
                  color:
                      isAdvancedAnalysis
                          ? theme.primaryColor
                          : theme.primaryColor.withValues(alpha: 0.1),
                  textColor:
                      isAdvancedAnalysis ? Colors.white : theme.primaryColor,
                  iconColor:
                      isAdvancedAnalysis ? Colors.white : theme.primaryColor,
                  onTap: () => onAdvancedAnalysisChanged(true),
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
                              color: colorScheme.surface,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: colorScheme.outline.withValues(
                                  alpha: 0.2,
                                ),
                              ),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<Currency>(
                                dropdownColor: colorScheme.surface,
                                value: selectedCurrency,
                                isDense: true,
                                icon: const Icon(
                                  Icons.keyboard_arrow_down,
                                  size: 16,
                                ),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: colorScheme.onSurface,
                                ),
                                items:
                                    Currency.all
                                        .map(
                                          (c) => DropdownMenuItem(
                                            value: c,
                                            child: Text(c.code),
                                          ),
                                        )
                                        .toList(),
                                onChanged: (val) {
                                  if (val != null) onCurrencyChanged(val);
                                },
                              ),
                            ),
                          ),
                          _SelectorButton(
                            icon: Icons.calendar_today_rounded,
                            label: selectedPeriod.label,
                            color: theme.colorScheme.secondaryContainer,
                            textColor: theme.colorScheme.onSecondaryContainer,
                            onTap: () => _showPeriodPicker(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        selectedReport.label,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${'reports.period.label'.tr()} • ${DateFormat('MMM yyyy').format(dateRange.end)}',
                        style: theme.textTheme.bodySmall,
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

  void _showReportTypePicker(BuildContext context) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: theme.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'reports.select_report'.tr(),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ...ReportType.values.map((type) {
                final isSelected = selectedReport == type;
                return ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? theme.primaryColor
                              : theme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      type.icon,
                      color: isSelected ? Colors.white : theme.primaryColor,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    type.label,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? theme.primaryColor : null,
                    ),
                  ),
                  trailing:
                      isSelected
                          ? Icon(Icons.check_circle, color: theme.primaryColor)
                          : null,
                  onTap: () {
                    onReportChanged(type);
                    appNavigator.pop();
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showPeriodPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children:
                ReportPeriod.values.map((period) {
                  return ListTile(
                    title: Text(period.label),
                    selected: selectedPeriod == period,
                    onTap: () {
                      onPeriodChanged(period);
                      appNavigator.pop();
                    },
                  );
                }).toList(),
          ),
        );
      },
    );
  }
}

class _SelectorButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color textColor;
  final Color? iconColor;
  final VoidCallback onTap;

  const _SelectorButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.textColor,
    this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor ?? textColor, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.keyboard_arrow_down,
              color: iconColor ?? textColor,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
