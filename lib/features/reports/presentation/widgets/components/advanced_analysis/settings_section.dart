import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tadween/core/enums/reports/compare_period_type.dart';
import 'package:tadween/features/reports/presentation/widgets/components/styled_label_dropdown.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class AdvancedAnalysisSettingsSection extends StatelessWidget {
  final String selectedDataType;
  final String selectedAnalysisType;
  final ComparePeriod selectedComparePeriod;
  final String selectedGroupBy;
  final Function(String) onDataTypeChanged;
  final Function(String) onAnalysisTypeChanged;
  final Function(ComparePeriod) onComparePeriodChanged;
  final Function(String) onGroupByChanged;
  final bool initialExpanded;

  const AdvancedAnalysisSettingsSection({
    super.key,
    required this.selectedDataType,
    required this.selectedAnalysisType,
    required this.selectedComparePeriod,
    required this.selectedGroupBy,
    required this.onDataTypeChanged,
    required this.onAnalysisTypeChanged,
    required this.onComparePeriodChanged,
    required this.onGroupByChanged,
    this.initialExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
      ),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initialExpanded,
          leading: Icon(Icons.tune, color: theme.colorScheme.primary, size: 20),
          title: Text(
            LocaleKeys.reports_advanced_analysis_type.tr(),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StyledLabelDropdown<String>(
              label: LocaleKeys.reports_advanced_data_type.tr(),
              value: selectedDataType,
              items: const ['Financial Data', 'Operational Data'],
              itemLabel: (s) => s,
              onChanged: (val) => val != null ? onDataTypeChanged(val) : null,
              icon: Icons.data_usage,
            ),
            const SizedBox(height: 12),
            StyledLabelDropdown<String>(
              label: LocaleKeys.reports_advanced_analysis_type.tr(),
              value: selectedAnalysisType,
              items: const ['Detailed Analysis', 'Summary', 'Trend Analysis'],
              itemLabel: (s) => s,
              onChanged:
                  (val) => val != null ? onAnalysisTypeChanged(val) : null,
              icon: Icons.analytics_outlined,
            ),
            const SizedBox(height: 12),
            StyledLabelDropdown<ComparePeriod>(
              label: LocaleKeys.reports_advanced_compare_period.tr(),
              value: selectedComparePeriod,
              items: ComparePeriod.values,
              itemLabel: (c) => c.localizedName,
              onChanged:
                  (val) => val != null ? onComparePeriodChanged(val) : null,
              icon: Icons.compare_arrows,
            ),
            const SizedBox(height: 12),
            StyledLabelDropdown<String>(
              label: LocaleKeys.reports_advanced_group_by.tr(),
              value: selectedGroupBy,
              items: const ['No Grouping', 'Department', 'Branch', 'Project'],
              itemLabel: (s) => s,
              onChanged: (val) => val != null ? onGroupByChanged(val) : null,
              icon: Icons.group_work_outlined,
            ),
          ],
        ),
      ),
    );
  }
}
