part of 'read_file_cubit.dart';

sealed class ReadFileState extends Equatable {
  const ReadFileState();

  @override
  List<Object> get props => [];
}

final class ReadFileInitial extends ReadFileState {}

final class ReadFileLoading extends ReadFileState {
  final FileAction action;
  const ReadFileLoading({required this.action});
}

final class ReadFileSuccess extends ReadFileState {
  final ReadFileData data;
  final FileAction action;
  const ReadFileSuccess({required this.data, required this.action});
}

final class ReadFileError extends ReadFileState {
  final String message;
  final FileAction action;
  const ReadFileError({required this.message, required this.action});
}
