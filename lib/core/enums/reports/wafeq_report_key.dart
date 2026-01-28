enum WafeqReportKey {
  profitAndLoss,
  cashFlow,
  balanceSheet,
  trialBalance,
  intraCategoryAnalysis,
  analyticalLayers,
  structuralRatios,
  timeSeriesCommonSize,
  verticalBalanceSheetAnalysis,
  horizontalBalanceSheetAnalysis,
  verticalIncomeStatementCommonSizePl,
  cashFlowAnalysis,
  trendAnalysis,
  workingCapitalAnalysis,
  profitabilityRatios,
  liquidityRatios,
  leverageRatios,
  activityRatios,
  operatingEfficiencyAnalysis,
  detailedExpenseAnalysis,
  advancedProfitabilityAnalysis,
  advancedCostAnalysis,
  breakEvenAnalysis,
  financialForecastingAnalysis,
  accountMovementAnalysis,
  accountsReceivableAgeingAnalysis,
  accountsPayablePaymentAnalysis,
  cashConversionCycle,
  sensitivityAnalysis,
  dupontAnalysis,
  financialVolatilityAnalysis,
  predictiveRiskModel,
  earningsQualityIndex,
  financialSustainabilityIndex,
  financialStabilityIndex,
  earningsStabilityIndex,
  cashSufficiencyRatio,
  financialForecastingModel,
  scenarioAnalysis,
  varianceAnalysis,
  correlationAnalysis,
  regressionTrendAnalysis,
  benchmarkingAnalysis,
  customizableReportPlaceholder,
}

extension WafeqReportKeyX on WafeqReportKey {
  String get value {
    switch (this) {
      case WafeqReportKey.profitAndLoss:
        return 'Wafeq_profit_and_loss';
      case WafeqReportKey.cashFlow:
        return 'Wafeq_cash_flow';
      case WafeqReportKey.balanceSheet:
        return 'Wafeq_balance_sheet';
      case WafeqReportKey.trialBalance:
        return 'Wafeq_trial_balance';
      case WafeqReportKey.intraCategoryAnalysis:
        return 'Wafeq_intra_category_analysis';
      case WafeqReportKey.analyticalLayers:
        return 'Wafeq_analytical_layers';
      case WafeqReportKey.structuralRatios:
        return 'Wafeq_structural_ratios';
      case WafeqReportKey.timeSeriesCommonSize:
        return 'Wafeq_time_series_common_size';
      case WafeqReportKey.verticalBalanceSheetAnalysis:
        return 'Wafeq_vertical_balance_sheet_analysis';
      case WafeqReportKey.horizontalBalanceSheetAnalysis:
        return 'Wafeq_horizontal_balance_sheet_analysis';
      case WafeqReportKey.verticalIncomeStatementCommonSizePl:
        return 'Wafeq_vertical_income_statement_common_size_pl';
      case WafeqReportKey.cashFlowAnalysis:
        return 'Wafeq_cash_flow_analysis';
      case WafeqReportKey.trendAnalysis:
        return 'Wafeq_trend_analysis';
      case WafeqReportKey.workingCapitalAnalysis:
        return 'Wafeq_working_capital_analysis';
      case WafeqReportKey.profitabilityRatios:
        return 'Wafeq_profitability_ratios';
      case WafeqReportKey.liquidityRatios:
        return 'Wafeq_liquidity_ratios';
      case WafeqReportKey.leverageRatios:
        return 'Wafeq_leverage_ratios';
      case WafeqReportKey.activityRatios:
        return 'Wafeq_activity_ratios';
      case WafeqReportKey.operatingEfficiencyAnalysis:
        return 'Wafeq_operating_efficiency_analysis';
      case WafeqReportKey.detailedExpenseAnalysis:
        return 'Wafeq_detailed_expense_analysis';
      case WafeqReportKey.advancedProfitabilityAnalysis:
        return 'Wafeq_advanced_profitability_analysis';
      case WafeqReportKey.advancedCostAnalysis:
        return 'Wafeq_advanced_cost_analysis';
      case WafeqReportKey.breakEvenAnalysis:
        return 'Wafeq_break_even_analysis';
      case WafeqReportKey.financialForecastingAnalysis:
        return 'Wafeq_financial_forecasting_analysis';
      case WafeqReportKey.accountMovementAnalysis:
        return 'Wafeq_account_movement_analysis';
      case WafeqReportKey.accountsReceivableAgeingAnalysis:
        return 'Wafeq_accounts_receivable_ageing_analysis';
      case WafeqReportKey.accountsPayablePaymentAnalysis:
        return 'Wafeq_accounts_payable_payment_analysis';
      case WafeqReportKey.cashConversionCycle:
        return 'Wafeq_cash_conversion_cycle';
      case WafeqReportKey.sensitivityAnalysis:
        return 'Wafeq_sensitivity_analysis';
      case WafeqReportKey.dupontAnalysis:
        return 'Wafeq_dupont_analysis';
      case WafeqReportKey.financialVolatilityAnalysis:
        return 'Wafeq_financial_volatility_analysis';
      case WafeqReportKey.predictiveRiskModel:
        return 'Wafeq_predictive_risk_model';
      case WafeqReportKey.earningsQualityIndex:
        return 'Wafeq_earnings_quality_index';
      case WafeqReportKey.financialSustainabilityIndex:
        return 'Wafeq_financial_sustainability_index';
      case WafeqReportKey.financialStabilityIndex:
        return 'Wafeq_financial_stability_index';
      case WafeqReportKey.earningsStabilityIndex:
        return 'Wafeq_earnings_stability_index';
      case WafeqReportKey.cashSufficiencyRatio:
        return 'Wafeq_cash_sufficiency_ratio';
      case WafeqReportKey.financialForecastingModel:
        return 'Wafeq_financial_forecasting_model';
      case WafeqReportKey.scenarioAnalysis:
        return 'Wafeq_scenario_analysis';
      case WafeqReportKey.varianceAnalysis:
        return 'Wafeq_variance_analysis';
      case WafeqReportKey.correlationAnalysis:
        return 'Wafeq_correlation_analysis';
      case WafeqReportKey.regressionTrendAnalysis:
        return 'Wafeq_regression_trend_analysis';
      case WafeqReportKey.benchmarkingAnalysis:
        return 'Wafeq_benchmarking_analysis';
      case WafeqReportKey.customizableReportPlaceholder:
        return 'Wafeq_customizable_report_placeholder';
    }
  }
}
