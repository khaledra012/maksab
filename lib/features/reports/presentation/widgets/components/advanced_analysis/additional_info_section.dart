import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class AdvancedAnalysisAdditionalInfo extends StatelessWidget {
  final TextEditingController additionalDataController;
  final TextEditingController explanationController;
  final bool initialExpanded;

  const AdvancedAnalysisAdditionalInfo({
    super.key,
    required this.additionalDataController,
    required this.explanationController,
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
          leading: Icon(
            Icons.description_outlined,
            color: theme.colorScheme.primary,
            size: 20,
          ),
          title: Text(
            LocaleKeys.reports_advanced_additional_data.tr(),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              // crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSimpleInputBox(
                  context,
                  label: LocaleKeys.reports_advanced_additional_data.tr(),
                  hint: LocaleKeys.reports_advanced_additional_info_hint.tr(),
                  icon: Icons.table_chart_outlined,
                  controller: additionalDataController,
                  isOptional: true,
                ),
                _buildSimpleInputBox(
                  context,
                  label: LocaleKeys.reports_advanced_explanation.tr(),
                  hint: LocaleKeys.reports_advanced_explanation_hint.tr(),
                  icon: Icons.help_outline,
                  controller: explanationController,
                  isOptional: true,
                  footer: "Your explanation guides the AI analysis.",
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleInputBox(
    BuildContext context, {
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    bool isOptional = false,
    String? footer,
  }) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(icon, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isOptional)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      LocaleKeys.reports_advanced_optional.tr(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Text(hint, style: theme.textTheme.bodySmall),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: controller,
              maxLines: null,
              onTapUpOutside: (event) {
                FocusScope.of(context).unfocus();
              },
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
              decoration: InputDecoration(
                hintText: LocaleKeys.reports_advanced_enter_info.tr(),
                hintStyle: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
                contentPadding: const EdgeInsets.all(8),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: BorderSide(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  ),
                ),
              ),
            ),
          ),
          if (footer != null)
            Padding(
              padding: const EdgeInsets.only(left: 12, bottom: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 12,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    footer,
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
