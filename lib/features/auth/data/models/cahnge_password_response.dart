class ChangePasswordResponse {
  ChangePasswordResponse({
    required this.message,
    required this.error,
    required this.status,
    required this.code,
    required this.data,
  });

  final String message;
  final bool? error;
  final String? status;
  final num code;
  final ChangePasswordData? data;

  factory ChangePasswordResponse.fromJson(Map<String, dynamic> json) {
    return ChangePasswordResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      code: json["code"],
      data:
          json["data"] == null
              ? null
              : ChangePasswordData.fromJson(json["data"]),
    );
  }
}

class ChangePasswordData {
  ChangePasswordData({required this.customerId});

  final num customerId;

  factory ChangePasswordData.fromJson(Map<String, dynamic> json) {
    return ChangePasswordData(customerId: json["CustomerId"]);
  }
}
