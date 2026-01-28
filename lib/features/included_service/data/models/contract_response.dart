import 'package:tadween/core/entities/pagination_meta.dart';

class ContractResponse {
  ContractResponse({
    required this.message,
    required this.error,
    required this.status,
    required this.command,
    required this.code,
    required this.data,
  });

  final String? message;
  final bool? error;
  final String? status;
  final String? command;
  final num? code;
  final ContractData data;

  factory ContractResponse.fromJson(Map<String, dynamic> json) {
    return ContractResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      data: ContractData.fromJson(json["data"]),
    );
  }
}

class ContractData {
  ContractData({required this.meta, required this.results});

  final PaginationMeta meta;
  final List<ContractResult> results;

  factory ContractData.fromJson(Map<String, dynamic> json) {
    return ContractData(
      meta: PaginationMeta.fromJson(json["meta"] ?? {}),
      results:
          json["results"] == null
              ? []
              : List<ContractResult>.from(
                json["results"]!.map((x) => ContractResult.fromJson(x)),
              ),
    );
  }
}

class ContractResult {
  ContractResult({
    required this.contractId,
    required this.contractTaskName,
    required this.package,
    required this.contractSubPackage,
  });

  final int contractId;
  final String contractTaskName;
  final Package? package;
  final List<ContractSubPackage> contractSubPackage;

  factory ContractResult.fromJson(Map<String, dynamic> json) {
    return ContractResult(
      contractId: json["ContractId"],
      contractTaskName: json["ContractTaskName"],
      package:
          json["Package"] == null ? null : Package.fromJson(json["Package"]),
      contractSubPackage:
          json["ContractSubPackage"] == null
              ? []
              : List<ContractSubPackage>.from(
                json["ContractSubPackage"]!.map(
                  (x) => ContractSubPackage.fromJson(x),
                ),
              ),
    );
  }
}

class ContractSubPackage {
  ContractSubPackage({
    required this.subPackageId,
    required this.subPackageName,
    required this.isApproved,
    required this.isCompleted,
  });

  final int subPackageId;
  final String subPackageName;
  final bool isApproved;
  final bool isCompleted;

  factory ContractSubPackage.fromJson(Map<String, dynamic> json) {
    return ContractSubPackage(
      subPackageId: json["SubPackageId"],
      subPackageName: json["SubPackageName"],
      isApproved: json["IsApproved"],
      isCompleted: json["IsCompleted"],
    );
  }

  Map<String, dynamic> toJson() => {
    "SubPackageId": subPackageId,
    "SubPackageName": subPackageName,
    "IsApproved": isApproved,
    "IsCompleted": isCompleted,
  };

  @override
  String toString() {
    return "$subPackageId, $subPackageName, $isApproved, $isCompleted, ";
  }
}

class Package {
  Package({
    required this.packageId,
    required this.packageName,
    required this.isApproved,
    required this.isCompleted,
  });

  final num packageId;
  final String packageName;
  final bool isApproved;
  final bool isCompleted;

  factory Package.fromJson(Map<String, dynamic> json) {
    return Package(
      packageId: json["PackageId"],
      packageName: json["PackageName"],
      isApproved: json["IsApproved"],
      isCompleted: json["IsCompleted"],
    );
  }
}
