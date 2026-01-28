import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/error/failures.dart';
import 'package:tadween/core/usecases/usecases.dart';
import 'package:tadween/features/auth/data/repositories/auth_local_impl.dart';

@Injectable()
class GetUserRefreshTokenUsecase extends UseCase<String?, NoParams> {
  final LocalRepository repository;

  GetUserRefreshTokenUsecase(this.repository);

  @override
  Future<Either<Failure, String?>> call(NoParams params) async {
    final refreshToken = await repository.getUserRefreshToken();
    return Right(refreshToken);
  }
}
