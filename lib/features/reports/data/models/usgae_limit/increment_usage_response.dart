class IncrementUsageResponse {
  IncrementUsageResponse({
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
  final Data data;

  factory IncrementUsageResponse.fromJson(Map<String, dynamic> json) {
    return IncrementUsageResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      data: Data.fromJson(json["data"]),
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
  });

  final num id;
  final num customerId;
  final num maxLimit;
  final num used;
  final num dailyUsed;

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json["Id"],
      customerId: json["CustomerId"],
      maxLimit: json["MaxLimit"],
      used: json["Used"],
      dailyUsed: json["DailyUsed"],
    );
  }
}
