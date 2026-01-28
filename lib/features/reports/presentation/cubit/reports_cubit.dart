import 'package:excel/excel.dart';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/features/reports/data/models/report_config_response.dart';
import 'package:tadween/features/reports/data/repositories/reports_repositiories.dart';
import 'package:tadween/features/reports/data/params/profit_and_loss_params.dart';
import 'package:tadween/features/reports/data/params/balance_sheet_params.dart';
import 'package:tadween/features/reports/data/params/date_and_currency_params.dart';
import 'package:tadween/features/reports/data/params/cash_flow_params.dart';
import 'package:tadween/features/reports/data/models/profit_and_loss_reposne.dart';
import 'package:tadween/features/reports/data/models/balance_sheet_response.dart';
import 'package:tadween/features/reports/data/models/cash_flow_response.dart';
import 'package:tadween/features/reports/data/models/trial_balance_response.dart';
import 'package:tadween/features/reports/data/services/analysis_service.dart';
import 'package:tadween/features/reports/data/models/analysis_result_model.dart';
import 'package:tadween/core/enums/reports/basic_report_type.dart';
import 'package:tadween/core/enums/reports/advanced_report_type.dart';
import 'package:tadween/core/enums/reports/diagnostic_reports_type.dart';
import 'package:tadween/features/reports/domain/entities/report_capability.dart';
import 'package:tadween/features/reports/data/mappers/report_mapper.dart';
import 'package:tadween/features/auth/presentation/cubit/login_info/login_info_cubit.dart';

part 'reports_state.dart';

@injectable
class ReportsCubit extends Cubit<ReportsState> {
  final ReportsRepository reportsRepository;
  final AnalysisService analysisService;
  final LoginInfoCubit loginInfoCubit;

  final List<ReportCapability> _capabilities = [];
  bool get isConfigLoaded => _capabilities.isNotEmpty;

  ReportsCubit({
    required this.reportsRepository,
    required this.analysisService,
    required this.loginInfoCubit,
  }) : super(ReportsInitial());

  Future<void> fetchAllReports() async {
    emit(ReportsLoading());
    final result = await reportsRepository.getAllReports();
    result.fold(
      (failure) => emit(ReportsFailure(message: failure.toString())),
      (response) {
        _processConfigResponse(response);
        emit(ReportsSuccess(response: response));
      },
    );
  }

  void _processConfigResponse(ReportConfigResponse response) {
    _capabilities.clear();
    final data = response.data;
    if (data == null) return;

    // 1. Process Standard Views (Financial Statements Tab)
    for (final item in data.financialStatements) {
      if (item.reportKey != null) {
        final capability = ReportMapper.mapFinancialStatementToCapability(
          item.reportKey!,
        );
        if (capability != null) {
          _capabilities.add(capability);
        }
      }
    }

    // 2. Process AI Analysis Capabilities (Advanced Analysis Tab)
    final aiItems = [
      ...data.financialStatements,
      ...data.financialRatios,
      ...data.aiAnalysis,
    ];

    for (final item in aiItems) {
      if (item.reportKey != null) {
        final capability = ReportMapper.mapAiAnalysisToCapability(
          item.reportKey!,
          item.allowedModels?.apiKey,
          item.allowedModels?.assistantId,
          item.allowedModels?.temperature,
        );
        if (capability != null) {
          _capabilities.add(capability);
        }
      }
    }
  }

  List<T> getAvailableReports<T>(List<T> allValues) {
    if (_capabilities.isEmpty) {
      return [];
    }
    final enabledTypes = _capabilities.map((c) => c.frontendType).toSet();
    return allValues.where((type) => enabledTypes.contains(type)).toList();
  }

  ReportCapability? getCapabilityFor(Object reportType) {
    try {
      final capability = _capabilities.firstWhere(
        (c) => c.frontendType == reportType,
      );
      return capability;
    } catch (_) {
      return null;
    }
  }

  String? getApiKeyFor(Object reportType) {
    try {
      final capability = _capabilities.firstWhere(
        (c) => c.frontendType == reportType,
      );
      return capability.apiKey;
    } catch (_) {
      return null;
    }
  }

  void resetAnalysis() {
    emit(ReportsInitial());
  }

  Future<void> fetchProfitAndLoss(ProfitAndLossParams params) async {
    emit(ProfitLossLoading());
    final result = await reportsRepository.getProfitAndLoss(params);
    result.fold(
      (failure) => emit(ProfitLossFailure(message: failure.toString())),
      (response) => emit(ProfitLossSuccess(response: response)),
    );
  }

  Future<void> fetchBalanceSheet(BalanceSheetParams params) async {
    emit(BalanceSheetLoading());
    final result = await reportsRepository.getBalanceSheet(params);
    result.fold(
      (failure) => emit(BalanceSheetFailure(message: failure.toString())),
      (response) => emit(BalanceSheetSuccess(response: response)),
    );
  }

  Future<void> fetchCashFlow(CashFlowParams params) async {
    emit(CashFlowLoading());
    final result = await reportsRepository.getCashFlow(params);
    result.fold(
      (failure) => emit(CashFlowFailure(message: failure.toString())),
      (response) => emit(CashFlowSuccess(response: response)),
    );
  }

  Future<void> fetchTrialBalance(DateAndCurrencyParams params) async {
    emit(TrialBalanceLoading());
    final result = await reportsRepository.getTrialBalance(params);
    result.fold(
      (failure) => emit(TrialBalanceFailure(message: failure.toString())),
      (response) => emit(TrialBalanceSuccess(response: response)),
    );
  }

  Future<void> performSmartAnalysis({
    required Object reportType,
    required DateAndCurrencyParams baseParams,
    required String languageCode,
    int periodCount = 1,
    PlatformFile? excelFile,
    String? quickExplanation,
    String? additionalData,
    Map<String, String>? filters,
  }) async {
    emit(ReportsSmartAnalysisLoading());
    try {
      // 0. Check Usage Limit
      final customerId = loginInfoCubit.user?.id;
      if (customerId != null) {
        final usageResult = await reportsRepository.getUsageInfo(customerId);
        bool limitReached = false;
        usageResult.fold(
          (l) =>
              null, // Ignore failure for now, or handle it? Assuming allowed if check fails or handle strictly?
          // Let's assume strict check. But if it fails, maybe we shouldn't block?
          // User asked: "if Used filed equal or greater than MaxLimit cannot ai report"
          // If we can't get usage, maybe safer to block or allow? defaulting to allowed for better UX if API fails?
          // Let's stick to the requirement: check response.
          (r) {
            // Assuming Data is not null
            if (r.data != null) {
              if (r.data!.used >= r.data!.maxLimit!) {
                limitReached = true;
              }
            }
          },
        );

        if (limitReached) {
          emit(
            ReportsUsageLimitReached(
              message: "You have reached your usage limit.",
            ),
          );
          return;
        }
      }

      String financialData = "";
      String typeLabel = "";
      final actualPeriodCount = periodCount > 0 ? periodCount : 1;

      // 1. Gather Data based on Report Type
      if (reportType is BasicReportType) {
        typeLabel = reportType.englishName;
        financialData = await _fetchDataForBasic(
          reportType,
          baseParams,
          actualPeriodCount,
        );
      } else if (reportType is AdvancedReportType) {
        typeLabel = reportType.englishName;
        financialData = await _fetchDataForAdvanced(
          reportType,
          baseParams,
          actualPeriodCount,
        );
      } else if (reportType is DiagnosticReportType) {
        typeLabel = reportType.englishName;
        financialData = await _fetchDataForDiagnostic(
          reportType,
          baseParams,
          actualPeriodCount,
        );
      }

      // 1.5 Parse Excel Data if available
      if (excelFile != null && excelFile.bytes != null) {
        try {
          final excel = Excel.decodeBytes(excelFile.bytes!);
          String excelContent =
              "\n\n📊 بيانات من ملف Excel تم رفعه (${excelFile.name}):\n";

          Map<String, dynamic> allSheetsData = {};

          for (var table in excel.tables.keys) {
            final rows = excel.tables[table]!.rows;
            // Extract data as List of Lists
            // We'll filter out empty rows/nulls if needed, or just map straight
            // Convert to List<List<String>> to ensure JSON compatibility
            final sheetData =
                rows.map((row) {
                  return row.map((e) => e?.value?.toString() ?? "").toList();
                }).toList();

            allSheetsData[table] = sheetData;
          }

          // Pretty print the JSON
          final jsonString = const JsonEncoder.withIndent(
            '  ',
          ).convert(allSheetsData);
          excelContent += "```json\n$jsonString\n```\n";
          excelContent +=
              "يرجى تحليل هذه البيانات مع البيانات المالية ودمج النتائج.\n";
          financialData += excelContent;
        } catch (e) {
          financialData += "\n(Error parsing Excel file: $e)\n";
        }
      }

      // Append Filters
      if (filters != null && filters.isNotEmpty) {
        financialData += "\n\n--- Report Configuration ---\n";
        filters.forEach((key, value) {
          financialData += "$key: $value\n";
        });
      }

      // Append Quick Explanation
      if (quickExplanation != null && quickExplanation.isNotEmpty) {
        financialData +=
            '\n\nشرح المستخدم السريع للتقرير (يرجى أخذ هذا في الاعتبار في التحليل): "$quickExplanation"';
      }

      // Append Additional Data
      if (additionalData != null && additionalData.isNotEmpty) {
        financialData += '\n\nبيانات إضافية من المستخدم: "$additionalData"';
      }

      // 2. Call AI Analysis
      final capability = getCapabilityFor(reportType);
      final apiKey = capability?.apiKey;

      if (apiKey == null) {
        throw Exception('AI Analysis is not enabled for this report type.');
      }

      final result = await analysisService.analyzeFinancialData(
        reportType: typeLabel,
        financialData: financialData,
        languageCode: languageCode,
        apiKey: apiKey,
        assistantId: capability?.assistantId,
        temperature: capability?.temperature,
      );

      // 3. Increment Usage Logic
      if (customerId != null) {
        await reportsRepository.incrementUsage(customerId);
      }

      emit(ReportsSmartAnalysisSuccess(analysis: result));
    } catch (e) {
      emit(ReportsSmartAnalysisFailure(message: e.toString()));
    }
  }

  Future<String> _fetchDataForBasic(
    BasicReportType type,
    DateAndCurrencyParams params,
    int periodCount,
  ) async {
    switch (type) {
      case BasicReportType.verticalBudgetAnalysis:
      case BasicReportType.horizontalBudgetAnalysis:
      case BasicReportType.debtRatios:
        final res = await reportsRepository.getBalanceSheet(
          BalanceSheetParams(
            currency: params.currency ?? 'SAR',
            date: params.toDate,
            periodCount: periodCount,
          ),
        );
        return res.fold((l) => throw l, (r) => "Balance Sheet:\n$r\n");

      case BasicReportType.incomeStatement:
      case BasicReportType.efficiencyRatios:
      case BasicReportType.expensesRatio:
      case BasicReportType.revenueRatio:
        final res = await reportsRepository.getProfitAndLoss(
          ProfitAndLossParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
            periodCount: periodCount,
          ),
        );
        return res.fold((l) => throw l, (r) => "Profit & Loss:\n$r\n");

      case BasicReportType.cashFlowAnalysis:
        final res = await reportsRepository.getCashFlow(
          CashFlowParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
          ),
        );
        return res.fold((l) => throw l, (r) => "Cash Flow:\n$r\n");

      case BasicReportType.trendAnalysis:
      case BasicReportType.general:
        final pl = await reportsRepository.getProfitAndLoss(
          ProfitAndLossParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
            periodCount: periodCount,
          ),
        );
        final bs = await reportsRepository.getBalanceSheet(
          BalanceSheetParams(
            currency: params.currency ?? 'SAR',
            date: params.toDate,
            periodCount: periodCount,
          ),
        );
        final cf = await reportsRepository.getCashFlow(
          CashFlowParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
          ),
        );

        String data = pl.fold((l) => "", (r) => "Profit & Loss:\n$r\n");
        data += bs.fold((l) => "", (r) => "Balance Sheet:\n$r\n");
        data += cf.fold((l) => "", (r) => "Cash Flow:\n$r\n");
        return data.isEmpty ? "No data available" : data;

      case BasicReportType.workingCapitalAnalysis:
      case BasicReportType.liquidityRatios:
        final bs = await reportsRepository.getBalanceSheet(
          BalanceSheetParams(
            currency: params.currency ?? 'SAR',
            date: params.toDate,
            periodCount: periodCount,
          ),
        );
        final cf = await reportsRepository.getCashFlow(
          CashFlowParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
          ),
        );
        String data = bs.fold((l) => "", (r) => "Balance Sheet:\n$r\n");
        data += cf.fold((l) => "", (r) => "Cash Flow:\n$r\n");
        return data.isEmpty ? "No data available" : data;

      case BasicReportType.profitabilityRatios:
        final pl = await reportsRepository.getProfitAndLoss(
          ProfitAndLossParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
            periodCount: periodCount,
          ),
        );
        final bs = await reportsRepository.getBalanceSheet(
          BalanceSheetParams(
            currency: params.currency ?? 'SAR',
            date: params.toDate,
            periodCount: periodCount,
          ),
        );
        String data = pl.fold((l) => "", (r) => "Profit & Loss:\n$r\n");
        data += bs.fold((l) => "", (r) => "Balance Sheet:\n$r\n");
        return data.isEmpty ? "No data available" : data;

      case BasicReportType.activityRatios:
        final bs = await reportsRepository.getBalanceSheet(
          BalanceSheetParams(
            currency: params.currency ?? 'SAR',
            date: params.toDate,
            periodCount: periodCount,
          ),
        );
        final pl = await reportsRepository.getProfitAndLoss(
          ProfitAndLossParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
            periodCount: periodCount,
          ),
        );
        String data = bs.fold((l) => "", (r) => "Balance Sheet:\n$r\n");
        data += pl.fold((l) => "", (r) => "Profit & Loss:\n$r\n");
        return data.isEmpty ? "No data available" : data;
    }
  }

  Future<String> _fetchDataForAdvanced(
    AdvancedReportType type,
    DateAndCurrencyParams params,
    int periodCount,
  ) async {
    switch (type) {
      case AdvancedReportType.accountsMovementAnalysis:
      case AdvancedReportType.financialIndependenceRatio:
        final res = await reportsRepository.getBalanceSheet(
          BalanceSheetParams(
            currency: params.currency ?? 'SAR',
            date: params.toDate,
            periodCount: periodCount,
          ),
        );
        return res.fold((l) => throw l, (r) => "Balance Sheet:\n$r\n");

      case AdvancedReportType.receivablesAgingAnalysis:
      case AdvancedReportType.inventoryCostDynamics:
      case AdvancedReportType.economicValueAdded:
      case AdvancedReportType.capitalAllocation:
        final bs = await reportsRepository.getBalanceSheet(
          BalanceSheetParams(
            currency: params.currency ?? 'SAR',
            date: params.toDate,
            periodCount: periodCount,
          ),
        );
        final pl = await reportsRepository.getProfitAndLoss(
          ProfitAndLossParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
            periodCount: periodCount,
          ),
        );
        String data = bs.fold((l) => "", (r) => "Balance Sheet:\n$r\n");
        data += pl.fold((l) => "", (r) => "Profit & Loss:\n$r\n");
        return data.isEmpty ? "No data available" : data;

      case AdvancedReportType.payablesBehaviorAnalysis:
        final pl = await reportsRepository.getProfitAndLoss(
          ProfitAndLossParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
            periodCount: periodCount,
          ),
        );
        final cf = await reportsRepository.getCashFlow(
          CashFlowParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
          ),
        );
        String data = pl.fold((l) => "", (r) => "Profit & Loss:\n$r\n");
        data += cf.fold((l) => "", (r) => "Cash Flow:\n$r\n");
        return data.isEmpty ? "No data available" : data;

      case AdvancedReportType.cashConversionCycle:
      case AdvancedReportType.financialStrategyMap:
      case AdvancedReportType.general:
        final bs = await reportsRepository.getBalanceSheet(
          BalanceSheetParams(
            currency: params.currency ?? 'SAR',
            date: params.toDate,
            periodCount: periodCount,
          ),
        );
        final pl = await reportsRepository.getProfitAndLoss(
          ProfitAndLossParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
            periodCount: periodCount,
          ),
        );
        final cf = await reportsRepository.getCashFlow(
          CashFlowParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
          ),
        );
        String data = bs.fold((l) => "", (r) => "Balance Sheet:\n$r\n");
        data += pl.fold((l) => "", (r) => "Profit & Loss:\n$r\n");
        data += cf.fold((l) => "", (r) => "Cash Flow:\n$r\n");
        return data.isEmpty ? "No data available" : data;

      case AdvancedReportType.workingCapitalPressureMap:
        final bs = await reportsRepository.getBalanceSheet(
          BalanceSheetParams(
            currency: params.currency ?? 'SAR',
            date: params.toDate,
            periodCount: periodCount,
          ),
        );
        final cf = await reportsRepository.getCashFlow(
          CashFlowParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
          ),
        );
        String data = bs.fold((l) => "", (r) => "Balance Sheet:\n$r\n");
        data += cf.fold((l) => "", (r) => "Cash Flow:\n$r\n");
        return data.isEmpty ? "No data available" : data;

      case AdvancedReportType.salesSeasonalityCycles:
      case AdvancedReportType.breakEvenMap:
        final pl = await reportsRepository.getProfitAndLoss(
          ProfitAndLossParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
            periodCount: periodCount,
          ),
        );
        return pl.fold((l) => throw l, (r) => "Profit & Loss:\n$r\n");
    }
  }

  Future<String> _fetchDataForDiagnostic(
    DiagnosticReportType type,
    DateAndCurrencyParams params,
    int periodCount,
  ) async {
    switch (type) {
      case DiagnosticReportType.sensitivityAnalysis:
      case DiagnosticReportType.earningsStabilityIndex:
      case DiagnosticReportType.financialForecastModel:
      case DiagnosticReportType.scenarioAnalysis:
      case DiagnosticReportType.varianceAnalysis:
        final pl = await reportsRepository.getProfitAndLoss(
          ProfitAndLossParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
            periodCount: periodCount,
          ),
        );
        return pl.fold((l) => throw l, (r) => "Profit & Loss:\n$r\n");

      case DiagnosticReportType.dupontAnalysis:
      case DiagnosticReportType.earningsQualityIndex:
        final pl = await reportsRepository.getProfitAndLoss(
          ProfitAndLossParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
            periodCount: periodCount,
          ),
        );
        final bs = await reportsRepository.getBalanceSheet(
          BalanceSheetParams(
            currency: params.currency ?? 'SAR',
            date: params.toDate,
            periodCount: periodCount,
          ),
        );
        String data = pl.fold((l) => "", (r) => "Profit & Loss:\n$r\n");
        data += bs.fold((l) => "", (r) => "Balance Sheet:\n$r\n");
        return data.isEmpty ? "No data available" : data;

      case DiagnosticReportType.financialVolatilityAnalysis:
        final bs = await reportsRepository.getBalanceSheet(
          BalanceSheetParams(
            currency: params.currency ?? 'SAR',
            date: params.toDate,
            periodCount: periodCount,
          ),
        );
        final cf = await reportsRepository.getCashFlow(
          CashFlowParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
          ),
        );
        String data = bs.fold((l) => "", (r) => "Balance Sheet:\n$r\n");
        data += cf.fold((l) => "", (r) => "Cash Flow:\n$r\n");
        return data.isEmpty ? "No data available" : data;

      case DiagnosticReportType.predictiveRiskModel:
      case DiagnosticReportType.financialSustainabilityIndex:
      case DiagnosticReportType.correlationAnalysis:
      case DiagnosticReportType.general:
        final pl = await reportsRepository.getProfitAndLoss(
          ProfitAndLossParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
            periodCount: periodCount,
          ),
        );
        final bs = await reportsRepository.getBalanceSheet(
          BalanceSheetParams(
            currency: params.currency ?? 'SAR',
            date: params.toDate,
            periodCount: periodCount,
          ),
        );
        final cf = await reportsRepository.getCashFlow(
          CashFlowParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
          ),
        );

        String data = pl.fold((l) => "", (r) => "Profit & Loss:\n$r\n");
        data += bs.fold((l) => "", (r) => "Balance Sheet:\n$r\n");
        data += cf.fold((l) => "", (r) => "Cash Flow:\n$r\n");
        return data.isEmpty ? "No data available" : data;

      case DiagnosticReportType.financialStabilityIndex:
        final bs = await reportsRepository.getBalanceSheet(
          BalanceSheetParams(
            currency: params.currency ?? 'SAR',
            date: params.toDate,
            periodCount: periodCount,
          ),
        );
        return bs.fold((l) => throw l, (r) => "Balance Sheet:\n$r\n");

      case DiagnosticReportType.cashAdequacyRatio:
        final cf = await reportsRepository.getCashFlow(
          CashFlowParams(
            currency: params.currency ?? 'SAR',
            dateAfter: params.fromDate,
            dateBefore: params.toDate,
          ),
        );
        return cf.fold((l) => throw l, (r) => "Cash Flow:\n$r\n");
    }
  }
}
