import 'package:maksab/core/entities/pagination_meta.dart';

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
  ContractData({
    required this.meta,
    required this.results,
    required this.summary,
  });

  final PaginationMeta meta;
  final List<ContractResult> results;
  final ContractSummary summary;

  factory ContractData.fromJson(Map<String, dynamic> json) {
    return ContractData(
      meta: PaginationMeta.fromJson(json["meta"] ?? {}),
      results:
          json["results"] == null
              ? []
              : List<ContractResult>.from(
                json["results"]!.map((x) => ContractResult.fromJson(x)),
              ),
      summary:
          json["summary"] == null
              ? const ContractSummary()
              : ContractSummary.fromJson(json["summary"]),
    );
  }
}

class ContractSummary {
  final int totalContracts;
  final int totalMainPackages;
  final int totalActive;
  final int totalExpired;

  const ContractSummary({
    this.totalContracts = 0,
    this.totalMainPackages = 0,
    this.totalActive = 0,
    this.totalExpired = 0,
  });

  factory ContractSummary.fromJson(Map<String, dynamic> json) {
    return ContractSummary(
      totalContracts: (json["TotalContracts"]) as int,
      totalMainPackages: (json["TotalMainPackages"]) as int,
      totalActive: (json["TotalActive"]) as int,
      totalExpired: (json["TotalExpired"]) as int,
    );
  }
}

class ContractResult {
  ContractResult({
    required this.contractId,
    required this.contractNumber,
    required this.contractTaskName,
    required this.totalRecords,
    required this.totalCompleted,
    required this.package,
    required this.contractSubPackage,
  });

  final int contractId;
  final int? contractNumber;
  final String contractTaskName;
  final int? totalRecords;
  final int? totalCompleted;
  final Package? package;
  final List<ContractSubPackage> contractSubPackage;

  factory ContractResult.fromJson(Map<String, dynamic> json) {
    return ContractResult(
      contractId: json["ContractId"],
      contractNumber: json["ContractNumber"],
      contractTaskName: json["ContractTaskName"],
      totalRecords: json["TotalRecords"],
      totalCompleted: json["TotalCompleted"],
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

  /// Compute total pending from the sub-packages list
  int get totalPending =>
      contractSubPackage
          .where(
            (s) =>
                s.status.toLowerCase() == 'pending' ||
                (!s.isApproved && !s.isExpired),
          )
          .length;

  /// Compute progress percentage (0.0 – 1.0)
  double get progressPercent {
    final total = contractSubPackage.length;
    if (total == 0) return 0.0;
    final done =
        contractSubPackage.where((s) => s.isCompleted || s.isApproved).length;
    return done / total;
  }
}

class ContractSubPackage {
  ContractSubPackage({
    required this.subPackageId,
    required this.subPackageName,
    required this.isApproved,
    required this.isCompleted,
    required this.status,
    this.endDate,
    this.historyDate,
  });

  final int subPackageId;
  final String subPackageName;
  final bool isApproved;
  final bool isCompleted;
  final String status; // "pending" | "expired" | "active" | "completed"
  final DateTime? endDate;
  final DateTime? historyDate;

  bool get isExpired => status.toLowerCase() == 'expired';
  bool get isPending =>
      status.toLowerCase() == 'pending' || (!isApproved && !isExpired);

  factory ContractSubPackage.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json["Status"] as String?) ?? '';
    // Derive status from booleans if the string is not provided
    final String resolvedStatus =
        rawStatus.isNotEmpty
            ? rawStatus.toLowerCase()
            : (json["IsCompleted"] == true
                ? 'completed'
                : json["IsApproved"] == true
                ? 'active'
                : 'pending');

    return ContractSubPackage(
      subPackageId: json["SubPackageId"],
      subPackageName: json["SubPackageName"],
      isApproved: json["IsApproved"],
      isCompleted: json["IsCompleted"],
      status: resolvedStatus,
      endDate:
          json["EndDate"] == null ? null : DateTime.tryParse(json["EndDate"]),
      historyDate:
          json["HistoryDate"] == null
              ? null
              : DateTime.tryParse(json["HistoryDate"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "SubPackageId": subPackageId,
    "SubPackageName": subPackageName,
    "IsApproved": isApproved,
    "IsCompleted": isCompleted,
    "Status": status,
    "EndDate": endDate?.toIso8601String(),
    "HistoryDate": historyDate?.toIso8601String(),
  };

  @override
  String toString() {
    return "$subPackageId, $subPackageName, $isApproved, $isCompleted, $status";
  }
}

class Package {
  Package({
    required this.packageId,
    required this.packageName,
    required this.isApproved,
    required this.isCompleted,
    required this.status,
    this.description,
    this.endDate,
    this.progressPercent,
  });

  final num packageId;
  final String packageName;
  final bool isApproved;
  final bool isCompleted;
  final String status; // "pending" | "active" | "completed" | "expired"
  final String? description;
  final DateTime? endDate;
  final double? progressPercent;

  bool get isPending => status.toLowerCase() == 'pending';
  bool get isExpired => status.toLowerCase() == 'expired';

  factory Package.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json["Status"] as String?) ?? '';
    final String resolvedStatus =
        rawStatus.isNotEmpty
            ? rawStatus.toLowerCase()
            : (json["IsCompleted"] == true
                ? 'completed'
                : json["IsApproved"] == true
                ? 'active'
                : 'pending');

    return Package(
      packageId: json["PackageId"],
      packageName: json["PackageName"],
      isApproved: json["IsApproved"],
      isCompleted: json["IsCompleted"],
      status: resolvedStatus,
      description: json["Description"] as String?,
      endDate:
          json["EndDate"] == null ? null : DateTime.tryParse(json["EndDate"]),
      progressPercent:
          json["ProgressPercent"] == null
              ? null
              : (json["ProgressPercent"] as num).toDouble(),
    );
  }
}
