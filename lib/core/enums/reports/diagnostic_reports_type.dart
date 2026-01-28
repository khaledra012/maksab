import 'package:easy_localization/easy_localization.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

enum DiagnosticReportType {
  scenarioAnalysis,
  varianceAnalysis,
  correlationAnalysis,
  sensitivityAnalysis,
  dupontAnalysis,
  financialVolatilityAnalysis,
  predictiveRiskModel,
  earningsQualityIndex,
  financialSustainabilityIndex,
  financialStabilityIndex,
  earningsStabilityIndex,
  cashAdequacyRatio,
  financialForecastModel,
  general,
}

extension DiagnosticReportTypeExtension on DiagnosticReportType {
  String get localizedName {
    switch (this) {
      case DiagnosticReportType.scenarioAnalysis:
        return LocaleKeys.reports_types_diagnostic_scenario_analysis.tr();
      case DiagnosticReportType.varianceAnalysis:
        return LocaleKeys.reports_types_diagnostic_variance_analysis.tr();
      case DiagnosticReportType.correlationAnalysis:
        return LocaleKeys.reports_types_diagnostic_correlation_analysis.tr();
      case DiagnosticReportType.sensitivityAnalysis:
        return LocaleKeys.reports_types_diagnostic_sensitivity_analysis.tr();
      case DiagnosticReportType.dupontAnalysis:
        return LocaleKeys.reports_types_diagnostic_dupont_analysis.tr();
      case DiagnosticReportType.financialVolatilityAnalysis:
        return LocaleKeys.reports_types_diagnostic_financial_volatility.tr();
      case DiagnosticReportType.predictiveRiskModel:
        return LocaleKeys.reports_types_diagnostic_predictive_risk.tr();
      case DiagnosticReportType.earningsQualityIndex:
        return LocaleKeys.reports_types_diagnostic_earnings_quality.tr();
      case DiagnosticReportType.financialSustainabilityIndex:
        return LocaleKeys.reports_types_diagnostic_sustainability_index.tr();
      case DiagnosticReportType.financialStabilityIndex:
        return LocaleKeys.reports_types_diagnostic_stability_index.tr();
      case DiagnosticReportType.earningsStabilityIndex:
        return LocaleKeys.reports_types_diagnostic_earnings_stability.tr();
      case DiagnosticReportType.cashAdequacyRatio:
        return LocaleKeys.reports_types_diagnostic_cash_adequacy.tr();
      case DiagnosticReportType.financialForecastModel:
        return LocaleKeys.reports_types_diagnostic_forecast_model.tr();
      case DiagnosticReportType.general:
        return LocaleKeys.reports_types_diagnostic_general.tr();
    }
  }

  // Maintaining compatibility for now
  // Maintaining compatibility for now
  String get name => localizedName;
  String get arabicName => localizedName;
  String get englishName => localizedName;
}
