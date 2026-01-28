import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/error/failures.dart';
import 'package:tadween/core/widgets/toast.dart';
import 'package:tadween/features/auth/data/models/login_response.dart';
import 'package:tadween/features/auth/data/repositories/auth_repo_impl.dart';
import 'package:tadween/features/auth/domain/params/login_params.dart';
import 'package:tadween/features/auth/domain/usecases/getters/get_user_refresh_token_usecase.dart';
import 'package:tadween/features/auth/domain/usecases/setters/set_cached_user_usecase.dart';
import 'package:tadween/features/auth/domain/usecases/setters/set_user_refresh_token_usecase.dart';
import 'package:tadween/features/auth/domain/usecases/setters/set_user_token_usecase.dart';
import 'package:tadween/features/auth/presentation/cubit/login_info/login_info_cubit.dart';
import 'package:tadween/features/chat/presentation/pages/all_rooms_screen.dart';
import 'package:tadween/features/home/presentation/pages/main_screen.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:tadween/injection_container.dart';
part 'login_state.dart';

@injectable
class LoginCubit extends Cubit<LoginState> {
  final AuthRepository authRepository;
  final SetUserTokenUseCase setUserTokenUseCase;
  final SetCachedUserUseCase setCachedUserUseCase;
  final SetUserRefreshTokenUsecase setUserRefreshTokenUsecase;
  final GetUserRefreshTokenUsecase getUserRefreshTokenUsecase;

  LoginCubit({
    required this.authRepository,
    required this.setUserTokenUseCase,
    required this.setCachedUserUseCase,
    required this.setUserRefreshTokenUsecase,
    required this.getUserRefreshTokenUsecase,
  }) : super(LoginInitialState());

  void login(String phone, String password, {bool isEmployee = false}) async {
    emit(LoginLoadingState());
    final result =
        isEmployee
            ? await authRepository.employeeLogin(
              LoginParams(method: phone, password: password),
            )
            : await authRepository.clientLogin(
              LoginParams(method: phone, password: password),
            );
    result.fold(
      (Failure failure) {
        showErorrToast(failure.message);
        emit(LoginErrorState(message: failure.message));
      },
      (LoginResponse r) async {
        showSucessToast(LocaleKeys.auth_login_success_message.tr());
        await cacheUserData(r.user);
        sl<LoginInfoCubit>().updateUser(r.user);

        // Register Device Token
        authRepository.registerDeviceToken(
          ownerId: r.user.id.toString(),
          ownerType: isEmployee ? "User" : "Customer",
        );

        if (isEmployee) {
          appNavigator.popUtill(screen: const AllRoomsScreen());
        } else {
          appNavigator.popUtill(screen: MainScreen());
        }
        emit(LoginSuccessState());
      },
    );
  }

  Future<void> cacheUserData(User user) async {
    final tokenResult = await setUserTokenUseCase(user.accessToken);
    final refreshTokenResult = await setUserRefreshTokenUsecase(
      user.refreshToken,
    );
    final userResult = await setCachedUserUseCase(user);
    if (tokenResult.isLeft() ||
        userResult.isLeft() ||
        refreshTokenResult.isLeft()) {
      emit(LoginErrorState(message: 'حدث خطأ في التخزين'));
    }
  }
}
