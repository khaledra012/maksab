import 'package:maksab/features/home/data/models/subscription_model.dart';

class HomeResponse {
  HomeResponse({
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
  final HomeData data;

  factory HomeResponse.fromJson(Map<String, dynamic> json) {
    return HomeResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      data: HomeData.fromJson(json["data"]),
    );
  }
}

class HomeData {
  final int joinedChats;
  final SubScription subScription;
  final Client client;
  HomeData({
    required this.joinedChats,
    required this.subScription,
    required this.client,
  });

  factory HomeData.fromJson(Map<String, dynamic> json) {
    return HomeData(
      joinedChats: json["JoinedChats"],
      subScription: SubScription.fromJson(json["SubScription"]),
      client: Client.fromJson(json["Client"]),
    );
  }
}

class Client {
  final num? id;
  final String? country;
  final String? adress;
  final String name;
  final String phoneNumber;
  final String? phoneNumber2;
  final String email;
  final String? url;
  final String type;
  final String? workType;
  final String? status;
  final DateTime? createdAt;
  final ContactWay? contactWay;
  final ProductType? productType;
  final Branch? branch;
  final Nitch? nitch;
  final Interest? interest;
  final String? customerSocket;
  final String? customerOnlineStatus;
  Client({
    required this.id,
    required this.country,
    required this.adress,
    required this.name,
    required this.phoneNumber,
    required this.phoneNumber2,
    required this.email,
    required this.url,
    required this.type,
    required this.workType,
    required this.status,
    required this.createdAt,
    required this.contactWay,
    required this.productType,
    required this.branch,
    required this.nitch,
    required this.interest,
    required this.customerSocket,
    required this.customerOnlineStatus,
  });

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: json["Id"],
      country: json["Country"],
      adress: json["Adress"],
      name: json["Name"],
      phoneNumber: json["PhoneNumber"],
      phoneNumber2: json["PhoneNumber2"],
      email: json["Email"],
      url: json["Url"],
      type: json["Type"],
      workType: json["WorkType"],
      status: json["Status"],
      createdAt: DateTime.tryParse(json["CreatedAt"] ?? ""),
      contactWay:
          json["ContactWay"] == null
              ? null
              : ContactWay.fromJson(json["ContactWay"]),
      productType:
          json["ProductType"] == null
              ? null
              : ProductType.fromJson(json["ProductType"]),
      branch: json["Branch"] == null ? null : Branch.fromJson(json["Branch"]),
      nitch: json["Nitch"] == null ? null : Nitch.fromJson(json["Nitch"]),
      interest:
          json["Interest"] == null ? null : Interest.fromJson(json["Interest"]),
      customerSocket: json["CustomerSocket"],
      customerOnlineStatus: json["CustomerOnlineStatus"],
    );
  }
}

class Branch {
  Branch({required this.branchName, required this.branchId});

  final String branchName;
  final num branchId;

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(branchName: json["BranchName"], branchId: json["BranchId"]);
  }
}

class ContactWay {
  ContactWay({required this.contactWayName, required this.contactWayId});

  final String contactWayName;
  final num contactWayId;

  factory ContactWay.fromJson(Map<String, dynamic> json) {
    return ContactWay(
      contactWayName: json["ContactWayName"],
      contactWayId: json["ContactWayId"],
    );
  }

  Map<String, dynamic> toJson() => {
    "ContactWayName": contactWayName,
    "ContactWayId": contactWayId,
  };

  @override
  String toString() {
    return "$contactWayName, $contactWayId, ";
  }
}

class Interest {
  Interest({required this.interestId, required this.interestName});

  final num interestId;
  final String interestName;

  factory Interest.fromJson(Map<String, dynamic> json) {
    return Interest(
      interestId: json["InterestId"],
      interestName: json["InterestName"],
    );
  }
}

class Nitch {
  Nitch({required this.nitchName, required this.nitchId});

  final String nitchName;
  final num nitchId;

  factory Nitch.fromJson(Map<String, dynamic> json) {
    return Nitch(nitchName: json["NitchName"], nitchId: json["NitchId"]);
  }
}

class ProductType {
  ProductType({required this.productTypeId, required this.productTypeName});

  final num? productTypeId;
  final String? productTypeName;

  factory ProductType.fromJson(Map<String, dynamic> json) {
    return ProductType(
      productTypeId: json["ProductTypeId"],
      productTypeName: json["ProductTypeName"],
    );
  }
}
