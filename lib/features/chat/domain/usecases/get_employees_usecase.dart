import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/error/failures.dart';
import 'package:tadween/core/usecases/usecases.dart';
import 'package:tadween/features/chat/data/models/employees_response.dart';
import 'package:tadween/features/chat/data/params/employees_params.dart';
import 'package:tadween/features/chat/data/repositories/chat_members_repository.dart';

@Injectable()
class GetEmployeesUseCase extends UseCase<EmployeesResponse, EmployeesParams> {
  final ChatMembersRepository repository;

  GetEmployeesUseCase(this.repository);

  @override
  Future<Either<Failure, EmployeesResponse>> call(
    EmployeesParams params,
  ) async {
    return await repository.getEmployees(params);
  }
}
