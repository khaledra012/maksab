import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/error/failures.dart';
import 'package:tadween/core/usecases/usecases.dart';
import 'package:tadween/features/auth/data/repositories/auth_local_impl.dart';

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
