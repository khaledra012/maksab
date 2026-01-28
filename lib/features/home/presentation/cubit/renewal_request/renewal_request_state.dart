part of 'renewal_request_cubit.dart';

sealed class RenewalRequestState extends Equatable {
  const RenewalRequestState();

  @override
  List<Object> get props => [];
}

final class RenewalRequestInitial extends RenewalRequestState {}

final class RenewalRequestLoading extends RenewalRequestState {}

final class RenewalRequestSuccess extends RenewalRequestState {
  const RenewalRequestSuccess();
}

final class RenewalRequestFailure extends RenewalRequestState {
  final String message;

  const RenewalRequestFailure({required this.message});
}
