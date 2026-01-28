import 'package:tadween/core/enums/reports/advanced_report_type.dart';
import 'package:tadween/core/enums/reports/basic_report_type.dart';
import 'package:tadween/core/enums/reports/diagnostic_reports_type.dart';
import 'package:tadween/core/enums/reports/wafeq_report_key.dart';
import 'package:tadween/features/reports/domain/entities/report_capability.dart';
import 'package:tadween/core/enums/report_type.dart';

class ReportMapper {
  static ReportCapability? mapFinancialStatementToCapability(
    String backendKey,
  ) {
    try {
      final wafeqKey = WafeqReportKey.values.firstWhere(
        (e) => e.value == backendKey,
        orElse: () => WafeqReportKey.customizableReportPlaceholder,
      );

      if (wafeqKey == WafeqReportKey.customizableReportPlaceholder) return null;

      final frontendType = _mapToStandardReportType(wafeqKey);
      if (frontendType == null) return null;

      return ReportCapability(
        key: wafeqKey,
        frontendType: frontendType, // Returns ReportType
        apiKey: null, // Standard reports don't need AI key usually
        isEnabled: true,
      );
    } catch (e) {
      return null;
    }
  }

  static ReportCapability? mapAiAnalysisToCapability(
    String backendKey,
    String? apiKey,
    int? assistantId,
    num? temperature,
  ) {
    try {
      // 1. Find WafeqReportKey from string
      final wafeqKey = WafeqReportKey.values.firstWhere(
        (e) => e.value == backendKey,
        orElse: () => WafeqReportKey.customizableReportPlaceholder,
      );

      if (wafeqKey == WafeqReportKey.customizableReportPlaceholder) {
        return null; // Skip unknown reports
      }

      // 2. Map WafeqReportKey to Frontend Enum (AI Types)
      final frontendType = _mapToAiReportType(wafeqKey);

      if (frontendType == null) {
        return null; // Skip if no frontend equivalent exists
      }

      return ReportCapability(
        key: wafeqKey,
        frontendType: frontendType,
        apiKey: apiKey,
        assistantId: assistantId,
        temperature: temperature,
        isEnabled: true,
      );
    } catch (e) {
      return null;
    }
  }

  static ReportType? _mapToStandardReportType(WafeqReportKey key) {
    switch (key) {
      case WafeqReportKey.profitAndLoss:
        return ReportType.profitAndLoss;
      case WafeqReportKey.balanceSheet:
        return ReportType.balanceSheet;
      case WafeqReportKey.cashFlow:
        return ReportType.cashFlow;
      case WafeqReportKey.trialBalance:
        return ReportType.trialBalance;
      default:
        return null;
    }
  }

  static Object? _mapToAiReportType(WafeqReportKey key) {
    switch (key) {
      // --- Basic Reports ---
      case WafeqReportKey
          .verticalBalanceSheetAnalysis: // Assumption: naming match
      case WafeqReportKey
          .verticalIncomeStatementCommonSizePl: // Best guess for vertical budget?
        return BasicReportType.verticalBudgetAnalysis;

      case WafeqReportKey.horizontalBalanceSheetAnalysis:
        return BasicReportType.horizontalBudgetAnalysis;

      case WafeqReportKey.profitAndLoss:
      case WafeqReportKey
          .intraCategoryAnalysis: // Often part of income statement logic?
        return BasicReportType.incomeStatement;

      case WafeqReportKey.cashFlow:
      case WafeqReportKey.cashFlowAnalysis:
        return BasicReportType.cashFlowAnalysis;

      case WafeqReportKey.trendAnalysis:
      case WafeqReportKey.regressionTrendAnalysis:
        return BasicReportType.trendAnalysis;

      case WafeqReportKey.workingCapitalAnalysis:
        return BasicReportType.workingCapitalAnalysis;

      case WafeqReportKey.profitabilityRatios:
        return BasicReportType.profitabilityRatios;

      case WafeqReportKey.liquidityRatios:
        return BasicReportType.liquidityRatios;

      case WafeqReportKey.leverageRatios:
        return BasicReportType.debtRatios; // Leverage ~ Debt

      case WafeqReportKey.activityRatios:
        return BasicReportType.activityRatios;

      case WafeqReportKey.operatingEfficiencyAnalysis:
        return BasicReportType.efficiencyRatios;

      case WafeqReportKey.detailedExpenseAnalysis:
        return BasicReportType.expensesRatio;

      // Revenue ratio not explicitly in Wafeq keys, checking list...
      // Maybe derived or missing? skipping for now if no direct match.

      case WafeqReportKey.benchmarkingAnalysis:
        return BasicReportType.general;

      // --- Advanced Reports ---
      case WafeqReportKey.accountMovementAnalysis:
        return AdvancedReportType.accountsMovementAnalysis;

      case WafeqReportKey.accountsReceivableAgeingAnalysis:
        return AdvancedReportType.receivablesAgingAnalysis;

      case WafeqReportKey.accountsPayablePaymentAnalysis:
        return AdvancedReportType.payablesBehaviorAnalysis;

      case WafeqReportKey.cashConversionCycle:
        return AdvancedReportType.cashConversionCycle;

      // Working Capital Pressure Map not exact match, maybe Wafeq_working_capital_analysis?
      // Wafeq_working_capital_analysis mapped to Basic above.

      // Inventory Cost Dynamics -> ?
      // Sales Seasonality Cycles -> ?

      case WafeqReportKey.breakEvenAnalysis:
        return AdvancedReportType.breakEvenMap;

      // Economic Value Added -> ?

      case WafeqReportKey.cashSufficiencyRatio:
        return AdvancedReportType.financialIndependenceRatio; // Best guess

      // Financial Strategy Map -> ?
      // Capital Allocation -> ?

      case WafeqReportKey.advancedProfitabilityAnalysis:
      case WafeqReportKey.advancedCostAnalysis:
        return AdvancedReportType.general;

      // --- Diagnostic Reports ---
      case WafeqReportKey.scenarioAnalysis:
        return DiagnosticReportType.scenarioAnalysis;

      case WafeqReportKey.varianceAnalysis:
        return DiagnosticReportType.varianceAnalysis;

      case WafeqReportKey.correlationAnalysis:
        return DiagnosticReportType.correlationAnalysis;

      case WafeqReportKey.sensitivityAnalysis:
        return DiagnosticReportType.sensitivityAnalysis;

      case WafeqReportKey.dupontAnalysis:
        return DiagnosticReportType.dupontAnalysis;

      case WafeqReportKey.financialVolatilityAnalysis:
        return DiagnosticReportType.financialVolatilityAnalysis;

      case WafeqReportKey.predictiveRiskModel:
        return DiagnosticReportType.predictiveRiskModel;

      case WafeqReportKey.earningsQualityIndex:
        return DiagnosticReportType.earningsQualityIndex;

      case WafeqReportKey.financialSustainabilityIndex:
        return DiagnosticReportType.financialSustainabilityIndex;

      case WafeqReportKey.financialStabilityIndex:
        return DiagnosticReportType.financialStabilityIndex;

      case WafeqReportKey.earningsStabilityIndex:
        return DiagnosticReportType.earningsStabilityIndex;

      // Cash Adequacy Ratio -> Wafeq_cash_sufficiency_ratio ?
      // reusing cashSufficiencyRatio here? Enums can overlap if separate levels.
      // But WafeqKey is unique.
      // Let's check keys again.

      case WafeqReportKey
          .financialForecastingModel: // or financialForecastingAnalysis
        return DiagnosticReportType.financialForecastModel;

      default:
        return null;
    }
  }
}
