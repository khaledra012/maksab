import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/error/failures.dart';
import 'package:tadween/core/util/network/data_source_result.dart';
import 'package:tadween/features/chat/data/datasources/chat_members_remote_data_source.dart';
import 'package:tadween/features/chat/data/models/employees_response.dart';
import 'package:tadween/features/chat/data/models/customers_response.dart';
import 'package:tadween/features/chat/data/params/employees_params.dart';
import 'package:tadween/features/chat/data/params/customers_params.dart';

abstract class ChatMembersRepository {
  Future<Either<Failure, EmployeesResponse>> getEmployees(
    EmployeesParams params,
  );
  Future<Either<Failure, CustomersResponse>> getCustomers(
    CustomersParams params,
  );
}

@LazySingleton(as: ChatMembersRepository)
class ChatMembersRepositoryImpl implements ChatMembersRepository {
  final ChatMembersRemoteDataSource dataSource;

  ChatMembersRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, EmployeesResponse>> getEmployees(
    EmployeesParams params,
  ) async {
    return await dataSource
        .getEmployees(params)
        .mapError((json) => EmployeesResponse.fromJson(json));
  }

  @override
  Future<Either<Failure, CustomersResponse>> getCustomers(
    CustomersParams params,
  ) async {
    return await dataSource
        .getCustomers(params)
        .mapError((json) => CustomersResponse.fromJson(json));
  }
}
