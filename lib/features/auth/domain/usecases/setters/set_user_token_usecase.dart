import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/error/failures.dart';
import 'package:tadween/core/usecases/usecases.dart';
import 'package:tadween/features/auth/data/repositories/auth_local_impl.dart';

@Injectable()
class SetUserTokenUseCase extends UseCase<Unit, String?> {
  final LocalRepository repository;

  SetUserTokenUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(String? params) async {
    repository.setUserAccessToken(params);
    return const Right(unit);
  }
}
