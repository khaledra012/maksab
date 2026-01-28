import 'package:equatable/equatable.dart';
import 'package:tadween/core/enums/code_status.dart';
import 'exceptions.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure({required this.message});
  @override
  List<Object> get props => <Object>[];
}

class ServerFailure extends Failure {
  final CodeStatus code;
  final Map<String, dynamic>? errorMap;
  const ServerFailure({
    required super.message,
    this.errorMap,
    this.code = CodeStatus.defaultCode,
  });
  factory ServerFailure.formServerException(ServerException exception) {
    return ServerFailure(
      message: exception.message,
      errorMap: exception.errorMap,
      code: exception.code,
    );
  }
}

class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}

class AuthFailure extends Failure {
  const AuthFailure() : super(message: '');
}
