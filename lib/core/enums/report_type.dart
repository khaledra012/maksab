import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

enum ReportType { trialBalance, profitAndLoss, balanceSheet, cashFlow }

// Extension to map ReportType to display string
extension ReportTypeExtension on ReportType {
  String get label {
    switch (this) {
      case ReportType.trialBalance:
        return LocaleKeys.reports_types_trial_balance.tr();
      case ReportType.profitAndLoss:
        return LocaleKeys.reports_types_profit_and_loss.tr();
      case ReportType.balanceSheet:
        return LocaleKeys.reports_types_balance_sheet.tr();
      case ReportType.cashFlow:
        return LocaleKeys.reports_types_cash_flow.tr();
    }
  }

  IconData get icon {
    switch (this) {
      case ReportType.trialBalance:
        return Icons.description_outlined;
      case ReportType.profitAndLoss:
        return Icons.receipt_long_outlined;
      case ReportType.balanceSheet:
        return Icons.balance_outlined;
      case ReportType.cashFlow:
        return Icons.summarize_outlined;
    }
  }
}
