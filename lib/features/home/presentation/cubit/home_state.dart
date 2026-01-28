import 'package:equatable/equatable.dart';
import 'package:tadween/features/home/data/models/home_response.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final HomeData homeData;

  const HomeLoaded(this.homeData);

  @override
  List<Object?> get props => [homeData];
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object?> get props => [message];
}

class HomeRenewalLoading extends HomeState {}

class HomeRenewalSuccess extends HomeState {}

class HomeRenewalError extends HomeState {
  final String message;

  const HomeRenewalError(this.message);

  @override
  List<Object?> get props => [message];
}
