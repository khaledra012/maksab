part of 'login_info_cubit.dart';

class LoginInfoState extends Equatable {
  final bool isLoading;
  final User? user;
  final bool hasUser;
  final bool hasNoUser;
  final bool finishedOnBoarding;
  final UserType? userType;
  final bool isClient;
  final bool isEmployee;

  const LoginInfoState({
    required this.isLoading,
    this.user,
    required this.hasUser,
    required this.hasNoUser,
    required this.finishedOnBoarding,
    this.userType,
    required this.isClient,
    required this.isEmployee,
  });

  factory LoginInfoState.initial() {
    return const LoginInfoState(
      isLoading: true,
      user: null,
      hasUser: false,
      hasNoUser: true,
      finishedOnBoarding: false,
      userType: null,
      isClient: false,
      isEmployee: false,
    );
  }

  LoginInfoState copyWith({
    bool? isLoading,
    User? user,
    bool? hasUser,
    bool? hasNoUser,
    bool? finishedOnBoarding,
    UserType? userType,
    bool? isClient,
    bool? isEmployee,
  }) {
    return LoginInfoState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      hasUser: hasUser ?? this.hasUser,
      hasNoUser: hasNoUser ?? this.hasNoUser,
      finishedOnBoarding: finishedOnBoarding ?? this.finishedOnBoarding,
      userType: userType ?? this.userType,
      isClient: isClient ?? this.isClient,
      isEmployee: isEmployee ?? this.isEmployee,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    user,
    hasUser,
    hasNoUser,
    finishedOnBoarding,
    userType,
    isClient,
    isEmployee,
  ];
}
