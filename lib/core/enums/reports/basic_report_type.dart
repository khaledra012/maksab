import 'package:easy_localization/easy_localization.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

enum BasicReportType {
  verticalBudgetAnalysis,
  horizontalBudgetAnalysis,
  incomeStatement,
  cashFlowAnalysis,
  trendAnalysis,
  workingCapitalAnalysis,
  profitabilityRatios,
  liquidityRatios,
  debtRatios,
  activityRatios,
  efficiencyRatios,
  expensesRatio,
  revenueRatio,
  general,
}

extension BasicReportTypeExtension on BasicReportType {
  String get localizedName {
    switch (this) {
      case BasicReportType.verticalBudgetAnalysis:
        return LocaleKeys.reports_types_basic_vertical_budget.tr();
      case BasicReportType.horizontalBudgetAnalysis:
        return LocaleKeys.reports_types_basic_horizontal_budget.tr();
      case BasicReportType.incomeStatement:
        return LocaleKeys.reports_types_basic_income_statement.tr();
      case BasicReportType.cashFlowAnalysis:
        return LocaleKeys.reports_types_basic_cash_flow_analysis.tr();
      case BasicReportType.trendAnalysis:
        return LocaleKeys.reports_types_basic_trend_analysis.tr();
      case BasicReportType.workingCapitalAnalysis:
        return LocaleKeys.reports_types_basic_working_capital.tr();
      case BasicReportType.profitabilityRatios:
        return LocaleKeys.reports_types_basic_profitability_ratios.tr();
      case BasicReportType.liquidityRatios:
        return LocaleKeys.reports_types_basic_liquidity_ratios.tr();
      case BasicReportType.debtRatios:
        return LocaleKeys.reports_types_basic_debt_ratios.tr();
      case BasicReportType.activityRatios:
        return LocaleKeys.reports_types_basic_activity_ratios.tr();
      case BasicReportType.efficiencyRatios:
        return LocaleKeys.reports_types_basic_efficiency_ratios.tr();
      case BasicReportType.expensesRatio:
        return LocaleKeys.reports_types_basic_expenses_ratio.tr();
      case BasicReportType.revenueRatio:
        return LocaleKeys.reports_types_basic_revenue_ratio.tr();
      case BasicReportType.general:
        return LocaleKeys.reports_types_basic_general.tr();
    }
  }

  // Maintaining compatibility for now
  String get name => localizedName;
  String get arabicName => localizedName;
  String get englishName => localizedName;
}
