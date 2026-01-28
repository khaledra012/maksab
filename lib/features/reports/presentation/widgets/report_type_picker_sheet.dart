import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadween/core/enums/report_type.dart';
import 'package:tadween/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/injection_container.dart';

class ReportTypePickerSheet extends StatelessWidget {
  final ReportType selectedReport;
  final Function(ReportType) onReportSelected;

  const ReportTypePickerSheet({
    super.key,
    required this.selectedReport,
    required this.onReportSelected,
  });

  @override
  Widget build(BuildContext context) {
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
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Text(
            LocaleKeys.reports_select_report.tr(),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...context
              .read<ReportsCubit>()
              .getAvailableReports(ReportType.values)
              .map((type) {
                final isSelected = selectedReport == type;
                return ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? Theme.of(context).primaryColor
                              : Theme.of(
                                context,
                              ).primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      type.icon,
                      color:
                          isSelected
                              ? Colors.white
                              : Theme.of(context).primaryColor,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    type.label,
                    style: TextStyle(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? Theme.of(context).primaryColor : null,
                    ),
                  ),
                  trailing:
                      isSelected
                          ? Icon(
                            Icons.check_circle,
                            color: Theme.of(context).primaryColor,
                          )
                          : null,
                  onTap: () {
                    onReportSelected(type);
                    appNavigator.pop();
                  },
                );
              }),
        ],
      ),
    );
  }
}
