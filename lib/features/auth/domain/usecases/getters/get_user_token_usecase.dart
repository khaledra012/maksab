import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:maksab/core/error/failures.dart';
import 'package:maksab/core/usecases/usecases.dart';
import 'package:maksab/features/auth/data/repositories/auth_local_impl.dart';

@Injectable()
class GetUserTokenUseCase extends UseCase<String?, NoParams> {
  final LocalRepository repository;

  GetUserTokenUseCase(this.repository);

  @override
  Future<Either<Failure, String?>> call(NoParams params) async {
    final token = await repository.getUserAccessToken();
    return Right(token);
  }
}
