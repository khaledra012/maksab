import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/usecases/usecases.dart';
import 'package:tadween/features/auth/data/models/login_response.dart';
import 'package:tadween/features/auth/domain/usecases/getters/get_cached_user_use_case.dart';
import 'package:tadween/features/auth/domain/usecases/getters/get_is_onboarding_finished_usecase.dart';
import 'package:tadween/features/auth/domain/usecases/getters/get_user_token_usecase.dart';
import 'package:tadween/features/auth/domain/usecases/setters/set_cached_user_usecase.dart';
import 'package:tadween/features/auth/domain/usecases/setters/set_is_onboarding_finished_usecase.dart';
import 'package:tadween/features/auth/domain/usecases/setters/set_user_token_usecase.dart';

part 'login_info_state.dart';

@Singleton()
class LoginInfoCubit extends Cubit<LoginInfoState> {
  final GetIsOnboardingFinishedUseCase _isOnboardingFinishedUseCase;
  final SetIsOnboardingFinishedUseCase _setIsOnboardingFinishedUseCase;
  final GetUserTokenUseCase _getUserTokenUseCase;
  final GetCachedUserUseCase _getCachedUserUseCase;
  final SetUserTokenUseCase _setUserTokenUseCase;
  final SetCachedUserUseCase _setCachedUserUseCase;

  LoginInfoCubit(
    this._isOnboardingFinishedUseCase,
    this._setIsOnboardingFinishedUseCase,
    this._getUserTokenUseCase,
    this._getCachedUserUseCase,
    this._setUserTokenUseCase,
    this._setCachedUserUseCase,
  ) : super(LoginInfoState.initial());

  User? _user;
  bool _hasUser = false;
  bool _finishedOnBoarding = false;

  // Getters
  User? get user => _user;
  bool get hasUser => _hasUser;
  bool get hasNoUser => !_hasUser;
  bool get finishedOnBoarding => _finishedOnBoarding;

  // Type-specific getters
  bool get isClient => _user?.isClient ?? false;
  bool get isEmployee => _user?.isEmployee ?? false;
  UserType? get userType => _user?.userType;

  // Get specific user data
  ClientUser? get clientUser => _user?.clientUser;
  EmployeeUser? get employeeUser => _user?.employeeUser;

  // Get common properties (works for both types)
  String? get userName => _user?.name;
  String? get userEmail => _user?.email;
  String? get accessToken => _user?.accessToken;
  String? get refreshToken => _user?.refreshToken;

  Future<void> init() async {
    final hasUserResult = await _getUserTokenUseCase(NoParams());
    hasUserResult.fold(
      (l) => _hasUser = false,
      (r) => _hasUser = r != null && r.isNotEmpty,
    );

    final finishedResult = await _isOnboardingFinishedUseCase(NoParams());
    finishedResult.fold(
      (l) {
        return _finishedOnBoarding = false;
      },
      (r) {
        return _finishedOnBoarding = r;
      },
    );

    final userResult = await _getCachedUserUseCase(NoParams());
    userResult.fold((l) {}, (r) => _user = r);

    emit(
      state.copyWith(
        isLoading: false,
        user: _user,
        hasUser: _hasUser,
        hasNoUser: !_hasUser,
        finishedOnBoarding: _finishedOnBoarding,
        userType: _user?.userType,
        isClient: _user?.isClient ?? false,
        isEmployee: _user?.isEmployee ?? false,
      ),
    );
  }

  Future<void> finishOnBoarding() async {
    final result = await _setIsOnboardingFinishedUseCase(true);
    result.fold((_) {}, (_) {
      _finishedOnBoarding = true;
      emit(state.copyWith(finishedOnBoarding: true));
    });
  }

  void clearCachedData() {
    _setUserTokenUseCase(null);
    _setCachedUserUseCase(null);
    _user = null;
    _hasUser = false;
    emit(
      state.copyWith(
        hasUser: false,
        hasNoUser: true,
        user: null,
        userType: null,
        isClient: false,
        isEmployee: false,
      ),
    );
  }

  void updateUser(User newUser) {
    _user = newUser;
    _hasUser = true;
    emit(
      state.copyWith(
        user: newUser,
        hasUser: true,
        hasNoUser: false,
        userType: newUser.userType,
        isClient: newUser.isClient,
        isEmployee: newUser.isEmployee,
      ),
    );
  }

  // Helper method to check if user has specific permission (for employees)
  bool hasPermission(String permission) {
    if (_user?.isEmployee == true) {
      return _user?.employeeUser?.userPermission.contains(permission) ?? false;
    }
    return false;
  }

  // Helper method to get user role key (for employees)
  // String? getUserRoleKey() {
  //   if (_user?.isEmployee == true) {
  //     return _user?.employeeUser?.userRole?.roleKey;
  //   }
  //   return null;
  // }

  // Helper method to check if user is in a specific role
  // bool hasRole(String roleKey) {
  //   return getUserRoleKey() == roleKey;
  // }

  // Helper method to get customer branch ID (for clients)
  num? getCustomerBranchId() {
    if (_user?.isClient == true) {
      return _user?.clientUser?.customerBranchId;
    }
    return null;
  }
}
