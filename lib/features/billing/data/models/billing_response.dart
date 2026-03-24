class BillingResponse {
  BillingResponse({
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
  final List<BillingData> data;

  factory BillingResponse.fromJson(Map<String, dynamic> json) {
    return BillingResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      data:
          json["data"] == null
              ? []
              : List<BillingData>.from(
                json["data"]!.map((x) => BillingData.fromJson(x)),
              ),
    );
  }
}

class BillingData {
  BillingData({
    required this.historyId,
    required this.historyDate,
    required this.historyEndDate,
    required this.historyAmount,
    required this.historyName,
    required this.historyPacks,
  });

  final num historyId;
  final DateTime historyDate;
  final DateTime? historyEndDate;
  final num historyAmount;
  final String historyName;
  // TODO: change this to the correct type
  final List<dynamic> historyPacks;

  factory BillingData.fromJson(Map<String, dynamic> json) {
    return BillingData(
      historyId: json["HistoryId"],
      historyDate: DateTime.parse(json["HistoryDate"]),
      historyEndDate: json["HistoryEndDate"] == null
          ? null
          : DateTime.parse(json["HistoryEndDate"]),
      historyAmount: json["HistoryAmount"],
      historyName: json["HistoryName"],
      historyPacks: json["HistoryPacks"],
    );
  }
}
