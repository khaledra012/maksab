class DeviceTokenResponse {
  final String? message;
  final bool? error;
  final String? status;
  final String? command;
  final int? code;
  final Data? data;
  DeviceTokenResponse({
    required this.message,
    required this.error,
    required this.status,
    required this.command,
    required this.code,
    required this.data,
  });

  factory DeviceTokenResponse.fromJson(Map<String, dynamic> json) {
    return DeviceTokenResponse(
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
  final int? deviceId;
  final String? deviceToken;
  final String? devicePlatform;
  final String? deviceOwnerType;
  final int? deviceOwnerId;
  Data({
    required this.deviceId,
    required this.deviceToken,
    required this.devicePlatform,
    required this.deviceOwnerType,
    required this.deviceOwnerId,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      deviceId: json["DeviceId"],
      deviceToken: json["DeviceToken"],
      devicePlatform: json["DevicePlatform"],
      deviceOwnerType: json["DeviceOwnerType"],
      deviceOwnerId: json["DeviceOwnerId"],
    );
  }
}



class DeviceTokenParams {
  final String? deviceToken;
  final String? devicePlatform;
  final String? deviceOwnerType;
  final String? deviceOwnerId;
  final String? deviceAppVersion;
  final String? deviceOsVersion;
  final String? deviceLocale;
  final String? deviceModel;
  final String? deviceName;
  DeviceTokenParams({
    required this.deviceToken,
    required this.devicePlatform,
    required this.deviceOwnerType,
    required this.deviceOwnerId,
    required this.deviceAppVersion,
    required this.deviceOsVersion,
    required this.deviceLocale,
    required this.deviceModel,
    required this.deviceName,
  });
  factory DeviceTokenParams.fromJson(Map<String, dynamic> json) {
    return DeviceTokenParams(
      deviceToken: json["DeviceToken"],
      devicePlatform: json["DevicePlatform"],
      deviceOwnerType: json["DeviceOwnerType"],
      deviceOwnerId: json["DeviceOwnerId"],
      deviceAppVersion: json["DeviceAppVersion"],
      deviceOsVersion: json["DeviceOsVersion"],
      deviceLocale: json["DeviceLocale"],
      deviceModel: json["DeviceModel"],
      deviceName: json["DeviceName"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "DeviceToken": deviceToken,
      "DevicePlatform": devicePlatform,
      "DeviceOwnerType": deviceOwnerType,
      "DeviceOwnerId": deviceOwnerId,
      "DeviceAppVersion": deviceAppVersion,
      "DeviceOsVersion": deviceOsVersion,
      "DeviceLocale": deviceLocale,
      "DeviceModel": deviceModel,
      "DeviceName": deviceName,
    };
  }
}
