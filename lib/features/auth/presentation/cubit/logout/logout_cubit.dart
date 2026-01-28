import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/widgets/toast.dart';
import 'package:tadween/features/auth/data/repositories/auth_repo_impl.dart';
import 'package:tadween/features/auth/presentation/pages/login_screen.dart';
import 'package:tadween/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:tadween/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:tadween/injection_container.dart';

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
        // Clear chat state and disconnect socket
        sl<ChatCubit>().clearAllState();
        showSucessToast("تم تسجيل الخروج بنجاح");
        appNavigator.popUtill(screen: LoginScreen());
      },
    );
  }
}
