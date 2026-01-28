import 'package:easy_localization/easy_localization.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

enum AdvancedReportType {
  accountsMovementAnalysis,
  receivablesAgingAnalysis,
  payablesBehaviorAnalysis,
  cashConversionCycle,
  workingCapitalPressureMap,
  inventoryCostDynamics,
  salesSeasonalityCycles,
  breakEvenMap,
  economicValueAdded,
  financialIndependenceRatio,
  financialStrategyMap,
  capitalAllocation,
  general,
}

extension AdvancedReportTypeExtension on AdvancedReportType {
  String get localizedName {
    switch (this) {
      case AdvancedReportType.accountsMovementAnalysis:
        return LocaleKeys.reports_types_advanced_accounts_movement.tr();
      case AdvancedReportType.receivablesAgingAnalysis:
        return LocaleKeys.reports_types_advanced_receivables_aging.tr();
      case AdvancedReportType.payablesBehaviorAnalysis:
        return LocaleKeys.reports_types_advanced_payables_behavior.tr();
      case AdvancedReportType.cashConversionCycle:
        return LocaleKeys.reports_types_advanced_cash_conversion.tr();
      case AdvancedReportType.workingCapitalPressureMap:
        return LocaleKeys.reports_types_advanced_working_capital_map.tr();
      case AdvancedReportType.inventoryCostDynamics:
        return LocaleKeys.reports_types_advanced_inventory_dynamics.tr();
      case AdvancedReportType.salesSeasonalityCycles:
        return LocaleKeys.reports_types_advanced_sales_seasonality.tr();
      case AdvancedReportType.breakEvenMap:
        return LocaleKeys.reports_types_advanced_break_even.tr();
      case AdvancedReportType.economicValueAdded:
        return LocaleKeys.reports_types_advanced_eva.tr();
      case AdvancedReportType.financialIndependenceRatio:
        return LocaleKeys.reports_types_advanced_financial_independence.tr();
      case AdvancedReportType.financialStrategyMap:
        return LocaleKeys.reports_types_advanced_financial_strategy.tr();
      case AdvancedReportType.capitalAllocation:
        return LocaleKeys.reports_types_advanced_capital_allocation.tr();
      case AdvancedReportType.general:
        return LocaleKeys.reports_types_advanced_general.tr();
    }
  }

  // Maintaining compatibility for now
  // Maintaining compatibility for now
  String get name => localizedName;
  String get arabicName => localizedName;
  String get englishName => localizedName;
}
