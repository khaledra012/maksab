import 'package:injectable/injectable.dart';
import 'package:tadween/core/util/network/api_base_helper.dart';
import 'package:tadween/core/util/network/data_source_result.dart';
import 'package:tadween/features/home/data/repositories/home_repository.dart';

abstract class HomeRemoteDataSource {
  DatasourceResult getHomeData();
  DatasourceResult renewalRequest(RenewalRequestParams params);
}

@LazySingleton(as: HomeRemoteDataSource)
class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final ApiBaseHelper apiBaseHelper;

  HomeRemoteDataSourceImpl(this.apiBaseHelper);
  @override
  DatasourceResult getHomeData() async {
    return await apiBaseHelper.get(url: 'client');
  }

  @override
  DatasourceResult renewalRequest(RenewalRequestParams params) async {
    return await apiBaseHelper.post(
      url: 'client/renewal',
      body: params.toJson(),
    );
  }
}
