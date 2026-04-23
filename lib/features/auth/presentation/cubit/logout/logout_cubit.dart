import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:maksab/core/widgets/toast.dart';
import 'package:maksab/features/auth/data/repositories/auth_repo_impl.dart';
import 'package:maksab/features/auth/presentation/pages/login_screen.dart';
import 'package:maksab/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:maksab/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/injection_container.dart';

part 'logout_state.dart';

@injectable
class LogoutCubit extends Cubit<LogoutState> {
  final AuthRepository authRepository;
  LogoutCubit({required this.authRepository}) : super(LogoutInitial());

  void logoutEvent(String refreshToken) async {
    emit(LogoutLoadingState());
    final result = await authRepository.logout(refreshToken);
    result.fold(
      (l) {
        emit(LogoutErrorState(message: l.message));
      },
      (r) async {
        sl<LoginInfoCubit>().clearCachedData();
        sl<ChatCubit>().clearAllState();
        showSucessToast(LocaleKeys.auth_logout_success_message.tr());
        appNavigator.popUtill(screen: const LoginScreen());
      },
    );
  }
}
