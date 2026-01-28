part of 'home_cubit.dart';

sealed class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object> get props => [];
}

final class HomeInitial extends HomeState {}

final class HomeDataLoading extends HomeState {}

final class HomeDataSuccess extends HomeState {
  final HomeResponse homeResponse;

  const HomeDataSuccess({required this.homeResponse});
}

final class HomeDataError extends HomeState {
  final String message;
  const HomeDataError({required this.message});

  @override
  List<Object> get props => [message];
}
