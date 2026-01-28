import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/error/failures.dart';
import 'package:tadween/core/util/network/data_source_result.dart';
import 'package:tadween/features/reports/data/datasources/reports_remote_datasource.dart';
import 'package:tadween/features/reports/data/models/report_config_response.dart';
import 'package:tadween/features/reports/data/models/usgae_limit/usage_info_response.dart';
import 'package:tadween/features/reports/data/models/usgae_limit/increment_usage_response.dart';
import 'package:tadween/features/reports/data/models/profit_and_loss_reposne.dart';
import 'package:tadween/features/reports/data/models/balance_sheet_response.dart';
import 'package:tadween/features/reports/data/models/cash_flow_response.dart';
import 'package:tadween/features/reports/data/models/trial_balance_response.dart';
import 'package:tadween/features/reports/data/params/balance_sheet_params.dart';
import 'package:tadween/features/reports/data/params/date_and_currency_params.dart';
import 'package:tadween/features/reports/data/params/profit_and_loss_params.dart';
import 'package:tadween/features/reports/data/params/cash_flow_params.dart';

abstract class ReportsRepository {
  Future<Either<Failure, ReportConfigResponse>> getAllReports();
  Future<Either<Failure, ProfitAndLossResponse>> getProfitAndLoss(
    ProfitAndLossParams params,
  );
  Future<Either<Failure, BalanceSheetResponse>> getBalanceSheet(
    BalanceSheetParams params,
  );
  Future<Either<Failure, CashFlowResponse>> getCashFlow(CashFlowParams params);
  Future<Either<Failure, TrialBalanceResponse>> getTrialBalance(
    DateAndCurrencyParams params,
  );
  Future<Either<Failure, UsageInfoResponse>> getUsageInfo(int customerId);
  Future<Either<Failure, IncrementUsageResponse>> incrementUsage(
    int customerId,
  );
}

@LazySingleton(as: ReportsRepository)
class ReportsRepositoryImpl implements ReportsRepository {
  final ReportsRemoteDatasource remoteDataSource;
  ReportsRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ReportConfigResponse>> getAllReports() async {
    return await remoteDataSource.getAllReports().mapError(
      (json) => ReportConfigResponse.fromJson(json),
    );
  }

  @override
  Future<Either<Failure, ProfitAndLossResponse>> getProfitAndLoss(
    ProfitAndLossParams params,
  ) async {
    return await remoteDataSource
        .getProfitAndLoss(params)
        .mapError((json) => ProfitAndLossResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, BalanceSheetResponse>> getBalanceSheet(
    BalanceSheetParams params,
  ) async {
    return await remoteDataSource
        .getBalanceSheet(params)
        .mapError((json) => BalanceSheetResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, CashFlowResponse>> getCashFlow(
    CashFlowParams params,
  ) async {
    return await remoteDataSource
        .getCashFlow(params)
        .mapError((json) => CashFlowResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, TrialBalanceResponse>> getTrialBalance(
    DateAndCurrencyParams params,
  ) async {
    return await remoteDataSource
        .getTrialBalance(params)
        .mapError((json) => TrialBalanceResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, UsageInfoResponse>> getUsageInfo(
    int customerId,
  ) async {
    return await remoteDataSource
        .getUsageInfo(customerId)
        .mapError((json) => UsageInfoResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, IncrementUsageResponse>> incrementUsage(
    int customerId,
  ) async {
    return await remoteDataSource
        .incrementUsage(customerId)
        .mapError((json) => IncrementUsageResponse.fromJson(json));
  }
}
