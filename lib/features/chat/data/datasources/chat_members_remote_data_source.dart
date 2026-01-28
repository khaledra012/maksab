import 'package:injectable/injectable.dart';
import 'package:tadween/core/util/network/api_base_helper.dart';
import 'package:tadween/core/util/network/data_source_result.dart';
import 'package:tadween/features/chat/data/params/employees_params.dart';
import 'package:tadween/features/chat/data/params/customers_params.dart';

abstract class ChatMembersRemoteDataSource {
  DatasourceResult getEmployees(EmployeesParams params);
  DatasourceResult getCustomers(CustomersParams params);
}

@LazySingleton(as: ChatMembersRemoteDataSource)
class ChatMembersRemoteDataSourceImpl implements ChatMembersRemoteDataSource {
  final ApiBaseHelper apiBaseHelper;

  ChatMembersRemoteDataSourceImpl(this.apiBaseHelper);

  @override
  DatasourceResult getEmployees(EmployeesParams params) async {
    return await apiBaseHelper.get(
      url: 'client/employees',
      queryParameters: params.toQuery(),
    );
  }

  @override
  DatasourceResult getCustomers(CustomersParams params) async {
    return await apiBaseHelper.get(
      url: 'client/clients',
      queryParameters: params.toQuery(),
    );
  }
}
