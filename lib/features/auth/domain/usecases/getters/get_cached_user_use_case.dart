import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/error/failures.dart';
import 'package:tadween/core/usecases/usecases.dart';
import 'package:tadween/features/auth/data/models/login_response.dart';
import 'package:tadween/features/auth/data/repositories/auth_local_impl.dart';

@Injectable()
class GetCachedUserUseCase extends UseCase<User?, NoParams> {
  final LocalRepository repository;

  GetCachedUserUseCase(this.repository);

  @override
  Future<Either<Failure, User?>> call(NoParams params) async {
    final user = await repository.getCachedUser();
    return Right(user);
  }
}
