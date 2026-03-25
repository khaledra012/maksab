import 'package:injectable/injectable.dart';
import 'package:maksab/core/util/network/api_base_helper.dart';
import 'package:maksab/core/util/network/data_source_result.dart';
import 'package:maksab/features/billing/data/repositories/billing_repository.dart';

abstract class BillingRemoteDataSource {
  DatasourceResult getBillingHistory(int contractId);
  DatasourceResult getSubPackageHistory(int historyId);
  DatasourceResult getClientFiles(ClientFileParams params);
  DatasourceResult readClientFile(ReadClientFileParams params);
}

@LazySingleton(as: BillingRemoteDataSource)
class BillingRemoteDataSourceImpl implements BillingRemoteDataSource {
  final ApiBaseHelper apiBaseHelper;

  BillingRemoteDataSourceImpl(this.apiBaseHelper);

  @override
  DatasourceResult getBillingHistory(int contractId) async {
    return await apiBaseHelper.get(url: 'client/history/$contractId');
  }

  @override
  DatasourceResult getSubPackageHistory(int historyId) async {
    return await apiBaseHelper.get(url: 'client/service/$historyId');
  }

  @override
  DatasourceResult getClientFiles(ClientFileParams params) async {
    return await apiBaseHelper.get(
      url: 'client/file/${params.id}',
      queryParameters: params.toQuery,
    );
  }

  @override
  DatasourceResult readClientFile(ReadClientFileParams params) async {
    return await apiBaseHelper.getBinaryStream(
      url: 'file',
      queryParameters: params.toParams,
    );
  }
}
