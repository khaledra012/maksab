class UsageInfoResponse {
  UsageInfoResponse({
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
  final Data? data;

  factory UsageInfoResponse.fromJson(Map<String, dynamic> json) {
    return UsageInfoResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );
  }
}

class Data {
  Data({
    required this.id,
    required this.customerId,
    required this.maxLimit,
    required this.used,
    required this.dailyUsed,
    required this.remainingLimit,
    required this.endDate,
    required this.currentMonth,
    required this.adjustedMaxLimit,
    required this.adjusted,
    required this.fromCache,
  });

  final num? id;
  final num? customerId;
  final num? maxLimit;
  final num used;
  final num dailyUsed;
  final num remainingLimit;
  final DateTime? endDate;
  final DateTime? currentMonth;
  final dynamic adjustedMaxLimit;
  final bool? adjusted;
  final bool? fromCache;

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json["Id"],
      customerId: json["CustomerId"],
      maxLimit: json["MaxLimit"],
      used: json["Used"],
      dailyUsed: json["DailyUsed"],
      remainingLimit: json["RemainingLimit"],
      endDate: DateTime.tryParse(json["EndDate"]),
      currentMonth: DateTime.tryParse(json["CurrentMonth"]),
      adjustedMaxLimit: json["AdjustedMaxLimit"],
      adjusted: json["Adjusted"],
      fromCache: json["FromCache"],
    );
  }
}
