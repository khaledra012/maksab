import 'package:easy_localization/easy_localization.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';

class SubPackageHistoryResponse {
  final String message;
  final bool error;
  final String status;
  final String? command;
  final int code;
  final List<SubPackageHistoryData> data;

  SubPackageHistoryResponse({
    required this.message,
    required this.error,
    required this.status,
    this.command,
    required this.code,
    required this.data,
  });

  factory SubPackageHistoryResponse.fromJson(Map<String, dynamic> json) {
    return SubPackageHistoryResponse(
      message: json['message'] ?? '',
      error: json['error'] ?? false,
      status: json['status'] ?? '',
      command: json['command'] is String ? json['command'] : null,
      code: json['code'] ?? 0,
      data:
          (json['data'] as List? ?? [])
              .map((e) => SubPackageHistoryData.fromJson(e))
              .toList(),
    );
  }
}

class SubPackageHistoryData {
  final int id;
  final bool isApproved;
  final DateTime? endDate;
  final SubPackageService service;
  final String? approvedBy;
  final String? completedBy;

  SubPackageHistoryData({
    required this.id,
    required this.isApproved,
    this.endDate,
    required this.service,
    this.approvedBy,
    this.completedBy,
  });

  factory SubPackageHistoryData.fromJson(Map<String, dynamic> json) {
    return SubPackageHistoryData(
      id: json['Id'] ?? 0,
      isApproved: json['IsApproved'] ?? false,
      endDate:
          json['EndDate'] != null && json['EndDate'] is String
              ? DateTime.parse(json['EndDate'])
              : null,
      service: SubPackageService.fromJson(json['Service'] ?? {}),
      approvedBy: json['ApprovedBy'] is String ? json['ApprovedBy'] : null,
      completedBy: json['CompletedBy'] is String ? json['CompletedBy'] : null,
    );
  }

  bool get isExpired => endDate != null && endDate!.isBefore(DateTime.now());

  String get statusLabel {
    if (isApproved) return LocaleKeys.completed.tr();
    if (isExpired) return LocaleKeys.expired.tr();
    return LocaleKeys.pending.tr();
  }
}

class SubPackageService {
  final int serviceId;
  final String serviceName;

  SubPackageService({required this.serviceId, required this.serviceName});

  factory SubPackageService.fromJson(Map<String, dynamic> json) {
    return SubPackageService(
      serviceId: json['ServiceId'] ?? 0,
      serviceName: json['ServiceName'] ?? '',
    );
  }
}
