import 'package:injectable/injectable.dart';
import 'package:tadween/core/util/network/api_base_helper.dart';
import 'package:tadween/core/util/network/data_source_result.dart';
import 'package:tadween/features/reports/data/params/balance_sheet_params.dart';
import 'package:tadween/features/reports/data/params/date_and_currency_params.dart';
import 'package:tadween/features/reports/data/params/profit_and_loss_params.dart';
import 'package:tadween/features/reports/data/params/cash_flow_params.dart';

abstract class ReportsRemoteDatasource {
  //Tadween Reports
  DatasourceResult getAllReports();
  // Usage Limit
  DatasourceResult getUsageInfo(int customerId);
  DatasourceResult incrementUsage(int customerId);
  //Wafeq Reports
  DatasourceResult getProfitAndLoss(ProfitAndLossParams params);
  DatasourceResult getBalanceSheet(BalanceSheetParams params);
  DatasourceResult getCashFlow(CashFlowParams params);
  DatasourceResult getTrialBalance(DateAndCurrencyParams params);
}

@LazySingleton(as: ReportsRemoteDatasource)
class ReportsRemoteDatasourceImpl implements ReportsRemoteDatasource {
  final ApiBaseHelper apiBaseHelper;
  final ApiBaseHelper? wafeqApi;

  ReportsRemoteDatasourceImpl(
    this.apiBaseHelper, {
    @Named('wafeqApi') this.wafeqApi,
  });

  @override
  DatasourceResult getAllReports() {
    return apiBaseHelper.get(url: 'client/reports');
  }

  @override
  DatasourceResult getProfitAndLoss(ProfitAndLossParams params) {
    return wafeqApi!.get(
      url: 'reports/profit-and-loss/',
      queryParameters: params.toQuery(),
    );
  }

  @override
  DatasourceResult getBalanceSheet(BalanceSheetParams params) {
    return wafeqApi!.get(
      url: 'reports/balance-sheet/',
      queryParameters: params.toQuery(),
    );
  }

  @override
  DatasourceResult getCashFlow(CashFlowParams params) {
    return wafeqApi!.get(
      url: 'reports/cash-flow/',
      queryParameters: params.toQuery(),
    );
  }

  @override
  DatasourceResult getTrialBalance(DateAndCurrencyParams params) {
    return wafeqApi!.get(
      url: 'reports/trial-balance/',
      queryParameters: params.toJson(),
    );
  }

  @override
  DatasourceResult getUsageInfo(int customerId) {
    return apiBaseHelper.get(url: 'usage/$customerId');
  }

  @override
  DatasourceResult incrementUsage(int customerId) {
    return apiBaseHelper.post(url: 'usage/$customerId/increment');
  }
}
