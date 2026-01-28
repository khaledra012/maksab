import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:tadween/core/error/exceptions.dart';
import 'package:tadween/core/error/failures.dart';

typedef DatasourceResult = Future<Response>;

extension ResponseExtentions on DatasourceResult {
  Future<Either<Failure, T>> mapError<T>(
    T Function(Map<String, dynamic> json) converter, {
    Function(T data)? onSuccess,
  }) async {
    try {
      final Response result = await this;
      final data = converter(result.data);
      if (result.statusCode == 200 && onSuccess != null) {
        await onSuccess(data);
      }
      return Right(data);
    } on ServerException catch (error) {
      return left(ServerFailure.formServerException(error));
    }
  }
}
