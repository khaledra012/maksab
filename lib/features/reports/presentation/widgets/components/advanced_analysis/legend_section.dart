import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class AdvancedAnalysisLegend extends StatelessWidget {
  const AdvancedAnalysisLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Column(
        children: [
          Text(
            LocaleKeys.reports_advanced_select_adjust_hint.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            LocaleKeys.reports_advanced_press_smart_hint.tr(),
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 4,
              children: [
                _buildLegendItem(
                  context,
                  Icons.auto_awesome,
                  LocaleKeys.reports_advanced_analysis.tr(),
                  colorScheme.primary,
                ),
                _buildLegendItem(
                  context,
                  Icons.storage,
                  LocaleKeys.reports_advanced_legend_original_api.tr(),
                  colorScheme.secondary,
                ),
                _buildLegendItem(
                  context,
                  Icons.upload_file,
                  LocaleKeys.reports_advanced_legend_excel_upload.tr(),
                  Colors.orange,
                ),
                _buildLegendItem(
                  context,
                  Icons.lightbulb_outline,
                  LocaleKeys.reports_advanced_legend_recommendations.tr(),
                  Colors.purple,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
