part of 'change_password_cubit.dart';

sealed class ChangePasswordState extends Equatable {
  const ChangePasswordState();

  @override
  List<Object> get props => [];
}

final class ChangePasswordInitial extends ChangePasswordState {}

final class ChangePasswordLoadingState extends ChangePasswordState {}

final class ChangePasswordSuccessState extends ChangePasswordState {
  final String message;
  const ChangePasswordSuccessState({required this.message});
}

final class ChangePasswordErrorState extends ChangePasswordState {
  final String message;
  const ChangePasswordErrorState({required this.message});
}
