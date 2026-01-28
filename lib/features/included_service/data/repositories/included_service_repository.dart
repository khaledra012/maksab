import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/error/failures.dart';
import 'package:tadween/core/util/network/data_source_result.dart';
import 'package:tadween/features/included_service/data/datasources/included_service_data_source.dart';
import 'package:tadween/features/included_service/data/models/contract_response.dart';

abstract class IncludedServiceRepository {
  Future<Either<Failure, ContractResponse>> getContracts(ContractParams params);
}

@LazySingleton(as: IncludedServiceRepository)
class IncludedServiceRepositoryImpl implements IncludedServiceRepository {
  final IncludedServiceDataSource dataSource;
  IncludedServiceRepositoryImpl(this.dataSource);
  @override
  Future<Either<Failure, ContractResponse>> getContracts(
    ContractParams params,
  ) async {
    return await dataSource
        .getContracts(params)
        .mapError((json) => ContractResponse.fromJson(json));
  }
}

class ContractParams {
  final int id;
  final int limit; // Query param
  final int page; // Query param
  final String type; // Query param

  const ContractParams({
    required this.id,
    required this.limit,
    required this.page,
    this.type = 'Basic',
  });

  Map<String, dynamic> toQuery() {
    return {'Limit': limit, 'Page': page, 'Type': type};
  }
}
