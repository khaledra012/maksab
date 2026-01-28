import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/error/failures.dart';
import 'package:tadween/core/util/network/data_source_result.dart';
import 'package:tadween/features/home/data/datasources/home_remote_data_source.dart';
import 'package:tadween/features/home/data/models/home_response.dart';

abstract class HomeRepository {
  Future<Either<Failure, HomeResponse>> getHomeData();
  Future<Either<Failure, Unit>> renewalRequest(RenewalRequestParams params);
}

@LazySingleton(as: HomeRepository)
class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource homeRemoteDataSource;

  HomeRepositoryImpl(this.homeRemoteDataSource);
  @override
  Future<Either<Failure, HomeResponse>> getHomeData() async {
    return await homeRemoteDataSource.getHomeData().mapError(
      (json) => HomeResponse.fromJson(json),
    );
  }

  @override
  Future<Either<Failure, Unit>> renewalRequest(RenewalRequestParams params) {
    return homeRemoteDataSource.renewalRequest(params).mapError((_) => unit);
  }
}

class RenewalRequestParams {
  final String contractId;
  final String months;
  final RenewalRequestType type;
  RenewalRequestParams({
    required this.contractId,
    required this.months,
    required this.type,
  });
  Map<String, dynamic> toJson() => {
    "ContractId": contractId,
    "Months": months,
    "Type": type.serverString,
  };
}

enum RenewalRequestType {
  renewal,
  upgrade;

  String get serverString {
    switch (this) {
      case RenewalRequestType.renewal:
        return "Renewal";
      case RenewalRequestType.upgrade:
        return "Upgrade";
    }
  }
}
