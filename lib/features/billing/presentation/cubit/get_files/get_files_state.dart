part of 'get_files_cubit.dart';

sealed class GetFilesState extends Equatable {
  const GetFilesState();

  @override
  List<Object> get props => [];
}

final class GetFilesInitial extends GetFilesState {}

final class GetFilesLoading extends GetFilesState {}

final class GetFilesSuccess extends GetFilesState {
  final List<FileData> files;
  const GetFilesSuccess({required this.files});
}

final class GetFilesError extends GetFilesState {
  final String message;
  const GetFilesError(this.message);
}
