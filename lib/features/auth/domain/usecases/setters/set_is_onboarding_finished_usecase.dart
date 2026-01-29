import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:maksab/core/error/failures.dart';
import 'package:maksab/core/usecases/usecases.dart';
import 'package:maksab/features/auth/data/repositories/auth_local_impl.dart';

@Injectable()
class SetIsOnboardingFinishedUseCase extends UseCase<Unit, bool> {
  final LocalRepository repository;

  SetIsOnboardingFinishedUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(bool params) async {
    repository.setFinishedOnBoarding(params);
    return const Right(unit);
  }
}
