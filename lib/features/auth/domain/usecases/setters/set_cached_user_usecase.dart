import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:maksab/core/error/failures.dart';
import 'package:maksab/core/usecases/usecases.dart';
import 'package:maksab/features/auth/data/models/login_response.dart';
import 'package:maksab/features/auth/data/repositories/auth_local_impl.dart';

@Injectable()
class SetCachedUserUseCase extends UseCase<Unit, User?> {
  final LocalRepository repository;

  SetCachedUserUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(User? params) async {
    repository.setCachedUser(params);
    return const Right(unit);
  }
}
