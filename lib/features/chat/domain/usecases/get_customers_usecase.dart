import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:maksab/core/error/failures.dart';
import 'package:maksab/core/usecases/usecases.dart';
import 'package:maksab/features/chat/data/models/customers_response.dart';
import 'package:maksab/features/chat/data/params/customers_params.dart';
import 'package:maksab/features/chat/data/repositories/chat_members_repository.dart';

@Injectable()
class GetCustomersUseCase extends UseCase<CustomersResponse, CustomersParams> {
  final ChatMembersRepository repository;

  GetCustomersUseCase(this.repository);

  @override
  Future<Either<Failure, CustomersResponse>> call(
    CustomersParams params,
  ) async {
    return await repository.getCustomers(params);
  }
}
