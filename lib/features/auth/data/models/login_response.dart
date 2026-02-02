import 'dart:convert';

import 'package:maksab/core/enums/user_role.dart';

// Enum to identify user type
enum UserType { client, employee }

// Main User class that can hold either ClientUser or EmployeeUser
class User {
  User({required this.userType, this.clientUser, this.employeeUser})
    : assert(
        (userType == UserType.client && clientUser != null) ||
            (userType == UserType.employee && employeeUser != null),
        'User data must match the specified user type',
      );

  final UserType userType;
  final ClientUser? clientUser;
  final EmployeeUser? employeeUser;

  // Check if user is a client
  bool get isClient => userType == UserType.client;

  // Check if user is an employee
  bool get isEmployee => userType == UserType.employee;

  // Get access token regardless of user type
  String get accessToken {
    if (isClient) return clientUser!.customerAccessToken;
    return employeeUser!.userAccessToken ?? '';
  }

  // Get refresh token regardless of user type
  String? get refreshToken {
    if (isClient) return clientUser!.customerRefreshToken;
    return employeeUser!.userRefreshToken;
  }

  // Get user name regardless of user type
  String get name {
    if (isClient) return clientUser!.customerName;
    return employeeUser!.userName ?? '';
  }

  // Get user email regardless of user type
  String get email {
    if (isClient) return clientUser!.customerEmail;
    return employeeUser!.userEmail ?? '';
  }

  //Get User Id
  int get id {
    if (isClient) return clientUser!.customerId;
    return employeeUser!.userId;
  }

  factory User.fromJson(Map<String, dynamic> json) {
    // Check which type of user data is present
    if (json.containsKey('CustomerId')) {
      return User(
        userType: UserType.client,
        clientUser: ClientUser.fromJson(json),
      );
    } else if (json.containsKey('UserId')) {
      return User(
        userType: UserType.employee,
        employeeUser: EmployeeUser.fromJson(json),
      );
    } else {
      throw Exception('Unknown user type in JSON data');
    }
  }

  Map<String, dynamic> toJson() {
    if (isClient) {
      return clientUser!.toJson();
    } else {
      return employeeUser!.toJson();
    }
  }

  String toRawJson() => json.encode(toJson());
}

class LoginResponse {
  LoginResponse({
    required this.message,
    required this.error,
    required this.status,
    required this.command,
    required this.code,
    required this.user,
  });

  final String message;
  final bool error;
  final String status;
  final String command;
  final num code;
  final User user;

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      user: User.fromJson(json["data"]),
    );
  }
}

class ClientUser {
  ClientUser({
    required this.customerId,
    required this.customerCountry,
    required this.customerAdress,
    required this.customerName,
    required this.customerPhoneNumber,
    required this.customerPhoneNumber2,
    required this.customerEmail,
    required this.customerBranchId,
    required this.customerBranchName,
    required this.customerOnlineStatus,
    required this.access,
    required this.customerAccessToken,
    required this.customerRefreshToken,
  });

  final int customerId;
  final String? customerCountry;
  final String? customerAdress;
  final String customerName;
  final String customerPhoneNumber;
  final String? customerPhoneNumber2;
  final String customerEmail;
  final num customerBranchId;
  final String customerBranchName;
  final String customerOnlineStatus;
  final List<Access> access;
  final String customerAccessToken;
  final String? customerRefreshToken;

  factory ClientUser.fromJson(Map<String, dynamic> json) {
    return ClientUser(
      customerId: json["CustomerId"],
      customerCountry: json["CustomerCountry"],
      customerAdress: json["CustomerAdress"],
      customerName: json["CustomerName"],
      customerPhoneNumber: json["CustomerPhoneNumber"],
      customerPhoneNumber2: json["CustomerPhoneNumber2"],
      access:
          json["Access"] == null
              ? []
              : List<Access>.from(
                json["Access"]!.map((x) => Access.fromJson(x)),
              ),
      customerEmail: json["CustomerEmail"],
      customerBranchId: json["CustomerBranchId"],
      customerBranchName: json["CustomerBranchName"],
      customerOnlineStatus: json["CustomerOnlineStatus"],
      customerAccessToken: json["CustomerAccessToken"],
      customerRefreshToken: json["CustomerRefreshToken"],
    );
  }

  String toRawJson() => json.encode(toJson());

  Map<String, dynamic> toJson() => {
    "CustomerId": customerId,
    "CustomerCountry": customerCountry,
    "CustomerAdress": customerAdress,
    "CustomerName": customerName,
    "CustomerPhoneNumber": customerPhoneNumber,
    "CustomerPhoneNumber2": customerPhoneNumber2,
    "CustomerEmail": customerEmail,
    "CustomerBranchId": customerBranchId,
    "CustomerBranchName": customerBranchName,
    "CustomerOnlineStatus": customerOnlineStatus,
    "Access": access.map((x) => x.toJson()).toList(),
    "CustomerAccessToken": customerAccessToken,
    "CustomerRefreshToken": customerRefreshToken,
  };
}

class Access {
  Access({
    required this.provider,
    required this.identifier,
    required this.secret,
  });

  final String provider;
  final String identifier;
  final String secret;

  factory Access.fromJson(Map<String, dynamic> json) {
    return Access(
      provider: json["Provider"],
      identifier: json["Identifier"],
      secret: json["Secret"],
    );
  }

  String toRawJson() => json.encode(toJson());

  Map<String, dynamic> toJson() => {
    "Provider": provider,
    "Identifier": identifier,
    "Secret": secret,
  };
}

class EmployeeUser {
  EmployeeUser({
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userJobTitle,
    required this.userStatus,
    required this.userPermission,
    required this.userSection,
    required this.userSubSection,
    required this.userRole,
    required this.userOnlineStatus,
    required this.googleConnected,
    required this.userAccessToken,
    required this.userRefreshToken,
  });

  final int userId;
  final String? userName;
  final String? userEmail;
  final String? userJobTitle;
  final UserStatus? userStatus;
  final List<String> userPermission;
  final UserSection? userSection;
  final UserSubSection? userSubSection;
  final UserRole? userRole;
  final String? userOnlineStatus;
  final bool? googleConnected;
  final String? userAccessToken;
  final String? userRefreshToken;

  factory EmployeeUser.fromJson(Map<String, dynamic> json) {
    return EmployeeUser(
      userId: json["UserId"],
      userName: json["UserName"],
      userEmail: json["UserEmail"],
      userJobTitle: json["UserJobTitle"],
      userStatus:
          json["UserStatus"] == null
              ? null
              : UserStatus.fromJson(json["UserStatus"]),
      userPermission:
          json["UserPermission"] == null
              ? []
              : List<String>.from(json["UserPermission"]!.map((x) => x)),
      userRole:
          json["UserRole"] == null ? null : UserRole.fromJson(json["UserRole"]),
      userSection:
          json["UserSection"] == null
              ? null
              : UserSection.fromJson(json["UserSection"]),
      userSubSection:
          json["UserSubSection"] == null
              ? null
              : UserSubSection.fromJson(json["UserSubSection"]),
      userOnlineStatus: json["UserOnlineStatus"],
      googleConnected: json["GoogleConnected"],
      userAccessToken: json["UserAccessToken"],
      userRefreshToken: json["UserRefreshToken"],
    );
  }

  String toRawJson() => json.encode(toJson());

  Map<String, dynamic> toJson() => {
    "UserId": userId,
    "UserName": userName,
    "UserEmail": userEmail,
    "UserJobTitle": userJobTitle,
    "UserStatus": userStatus?.toJson(),
    "UserPermission": userPermission,
    "UserSection": userSection?.toJson(),
    "UserSubSection": userSubSection?.toJson(),
    "UserRole": userRole?.toJson(),
    "UserOnlineStatus": userOnlineStatus,
    "GoogleConnected": googleConnected,
    "UserAccessToken": userAccessToken,
    "UserRefreshToken": userRefreshToken,
  };
}

class UserRole {
  UserRole({
    required this.roleId,
    required this.roleName,
    required this.roleKey,
  });

  final num roleId;
  final String roleName;
  final UserRoleEnum roleKey;

  factory UserRole.fromJson(Map<String, dynamic> json) {
    return UserRole(
      roleId: json["RoleId"],
      roleName: json["RoleName"],
      roleKey: UserRoleEnum.fromServerString(json["RoleKey"]),
    );
  }

  String toRawJson() => json.encode(toJson());

  Map<String, dynamic> toJson() => {
    "RoleId": roleId,
    "RoleName": roleName,
    "RoleKey": roleKey.toServerString(),
  };
}

class UserStatus {
  UserStatus({required this.statusId, required this.statusName});

  final num statusId;
  final String statusName;

  factory UserStatus.fromJson(Map<String, dynamic> json) {
    return UserStatus(
      statusId: json["StatusId"],
      statusName: json["StatusName"],
    );
  }

  String toRawJson() => json.encode(toJson());

  Map<String, dynamic> toJson() => {
    "StatusId": statusId,
    "StatusName": statusName,
  };
}

class UserSection {
  UserSection({
    required this.sectionId,
    required this.sectionName,
    required this.sectionKey,
  });

  final num sectionId;
  final String sectionName;
  final UserSectionEnum sectionKey;

  factory UserSection.fromJson(Map<String, dynamic> json) {
    return UserSection(
      sectionId: json["SectionId"],
      sectionName: json["SectionName"],
      sectionKey: UserSectionEnum.fromServerString(json["SectionKey"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "SectionId": sectionId,
    "SectionName": sectionName,
    "SectionKey": sectionKey.toServerString(),
  };
}

class UserSubSection {
  UserSubSection({
    required this.subSectionId,
    required this.subSectionName,
    required this.subSectionKey,
  });

  final num subSectionId;
  final String subSectionName;
  final UserSubSectionEnum subSectionKey;

  factory UserSubSection.fromJson(Map<String, dynamic> json) {
    return UserSubSection(
      subSectionId: json["SubSectionId"],
      subSectionName: json["SubSectionName"],
      subSectionKey: UserSubSectionEnum.fromServerString(json["SubSectionKey"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "SubSectionId": subSectionId,
    "SubSectionName": subSectionName,
    "SubSectionKey": subSectionKey.toServerString(),
  };
}
