import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/error/failures.dart';
import 'package:tadween/core/widgets/toast.dart';
import 'package:tadween/features/auth/data/models/cahnge_password_response.dart';
import 'package:tadween/features/auth/data/repositories/auth_repo_impl.dart';
import 'package:tadween/features/auth/domain/params/change_password_params.dart';
import 'package:tadween/injection_container.dart';

part 'change_password_state.dart';

@injectable
class ChangePasswordCubit extends Cubit<ChangePasswordState> {
  final AuthRepository authRepository;
  ChangePasswordCubit({required this.authRepository})
    : super(ChangePasswordInitial());

  void changePassword(String oldPassword, String newPassword) async {
    emit(ChangePasswordLoadingState());
    final result = await authRepository.changePassword(
      ChangePasswordParams(oldPassword: oldPassword, newPassword: newPassword),
    );
    result.fold(
      (Failure failure) {
        emit(ChangePasswordErrorState(message: failure.message));
        showErorrToast(failure.message);
      },
      (ChangePasswordResponse r) {
        emit(ChangePasswordSuccessState(message: r.message));
        showSucessToast(r.message);
        appNavigator.pop();
      },
    );
  }
}
