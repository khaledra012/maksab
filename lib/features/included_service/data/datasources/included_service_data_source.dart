import 'package:injectable/injectable.dart';
import 'package:tadween/core/util/network/api_base_helper.dart';
import 'package:tadween/core/util/network/data_source_result.dart';
import 'package:tadween/features/included_service/data/repositories/included_service_repository.dart';

abstract class IncludedServiceDataSource {
  DatasourceResult getContracts(ContractParams params);
}

@LazySingleton(as: IncludedServiceDataSource)
class IncludedServiceDataSourceImpl implements IncludedServiceDataSource {
  final ApiBaseHelper apiBaseHelper;

  IncludedServiceDataSourceImpl(this.apiBaseHelper);

  @override
  DatasourceResult getContracts(ContractParams params) async {
    return await apiBaseHelper.get(
      url: 'client/${params.id}',
      queryParameters: params.toQuery(),
    );
  }
}
