import 'package:flutter/material.dart';
import 'package:tadween/features/reports/data/models/report_period.dart';
import 'package:tadween/injection_container.dart';

class ReportPeriodPickerSheet extends StatelessWidget {
  final ReportPeriod selectedPeriod;
  final Function(ReportPeriod) onPeriodSelected;

  const ReportPeriodPickerSheet({
    super.key,
    required this.selectedPeriod,
    required this.onPeriodSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children:
            ReportPeriod.values.map((period) {
              return ListTile(
                title: Text(period.label),
                onTap: () {
                  onPeriodSelected(period);
                  appNavigator.pop();
                },
                selected: selectedPeriod == period,
              );
            }).toList(),
      ),
    );
  }
}
