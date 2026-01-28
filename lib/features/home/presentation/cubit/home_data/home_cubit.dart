import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/features/home/data/models/home_response.dart';
import 'package:tadween/features/home/data/repositories/home_repository.dart';
part 'home_state.dart';

@Injectable()
class HomeCubit extends Cubit<HomeState> {
  final HomeRepository homeRepository;
  HomeCubit({required this.homeRepository}) : super(HomeInitial());

  Future<void> getHomeData() async {
    emit(HomeDataLoading());
    final result = await homeRepository.getHomeData();
    if (isClosed) return;
    result.fold(
      (l) => emit(HomeDataError(message: l.message)),
      (r) => emit(HomeDataSuccess(homeResponse: r)),
    );
  }
}
