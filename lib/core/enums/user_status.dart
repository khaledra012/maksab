import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

enum UserStatusType {
  online,
  offline;

  static UserStatusType fromString(String name) {
    switch (name) {
      case 'ONLINE':
        return UserStatusType.online;
      case 'OFFLINE':
        return UserStatusType.offline;
      default:
        return UserStatusType.offline;
    }
  }

  String get label {
    switch (this) {
      case UserStatusType.online:
        return LocaleKeys.online.tr();
      case UserStatusType.offline:
        return LocaleKeys.offline.tr();
    }
  }

  Color get color {
    switch (this) {
      case UserStatusType.online:
        return Colors.green;
      case UserStatusType.offline:
        return Colors.grey;
    }
  }
}
