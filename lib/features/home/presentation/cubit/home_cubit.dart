import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/features/home/data/repositories/home_repository.dart';
import 'package:tadween/features/home/presentation/cubit/home_state.dart';

@injectable
class HomeCubit extends Cubit<HomeState> {
  final HomeRepository _homeRepository;

  HomeCubit(this._homeRepository) : super(HomeInitial());

  Future<void> getHomeData() async {
    emit(HomeLoading());
    final result = await _homeRepository.getHomeData();
    result.fold(
      (failure) => emit(HomeError(failure.message)),
      (response) => emit(HomeLoaded(response.data)),
    );
  }

  Future<void> renewalRequest(RenewalRequestParams params) async {
    emit(HomeRenewalLoading());
    final result = await _homeRepository.renewalRequest(params);
    result.fold(
      (failure) => emit(HomeRenewalError(failure.message)),
      (_) => emit(HomeRenewalSuccess()),
    );
  }
}
