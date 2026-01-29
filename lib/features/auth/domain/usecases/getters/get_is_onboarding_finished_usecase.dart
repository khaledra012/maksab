import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:maksab/core/error/failures.dart';
import 'package:maksab/core/usecases/usecases.dart';
import 'package:maksab/features/auth/data/repositories/auth_local_impl.dart';

@Injectable()
class GetIsOnboardingFinishedUseCase extends UseCase<bool, NoParams> {
  final LocalRepository repository;

  GetIsOnboardingFinishedUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(NoParams params) async {
    final isOnboardingFinished = await repository.finishedOnBoarding();
    return Right(isOnboardingFinished);
  }
}
