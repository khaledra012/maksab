import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

enum ReportPeriod {
  thisMonth,
  lastMonth,
  thisQuarter,
  lastQuarter,
  thisYear,
  lastYear,
  last3Months,
  last6Months,
  last12Months,
  custom;

  String get label {
    switch (this) {
      case ReportPeriod.thisMonth:
        return LocaleKeys.reports_period_this_month.tr();
      case ReportPeriod.lastMonth:
        return LocaleKeys.reports_period_last_month.tr();
      case ReportPeriod.thisQuarter:
        return LocaleKeys.reports_period_this_quarter.tr();
      case ReportPeriod.lastQuarter:
        return LocaleKeys.reports_period_last_quarter.tr();
      case ReportPeriod.thisYear:
        return LocaleKeys.reports_period_this_year.tr();
      case ReportPeriod.lastYear:
        return LocaleKeys.reports_period_last_year.tr();
      case ReportPeriod.last3Months:
        return LocaleKeys.reports_period_last_3_months.tr();
      case ReportPeriod.last6Months:
        return LocaleKeys.reports_period_last_6_months.tr();
      case ReportPeriod.last12Months:
        return LocaleKeys.reports_period_last_12_months.tr();
      case ReportPeriod.custom:
        return LocaleKeys.reports_period_custom.tr();
    }
  }

  DateTimeRange getRange() {
    final now = DateTime.now();
    switch (this) {
      case ReportPeriod.thisMonth:
        return DateTimeRange(
          start: DateTime(now.year, now.month, 1),
          end: DateTime(now.year, now.month + 1, 0),
        );
      case ReportPeriod.lastMonth:
        return DateTimeRange(
          start: DateTime(now.year, now.month - 1, 1),
          end: DateTime(now.year, now.month, 0),
        );
      case ReportPeriod.thisQuarter:
        final quarterStartMonth = (((now.month - 1) / 3).floor() * 3) + 1;
        return DateTimeRange(
          start: DateTime(now.year, quarterStartMonth, 1),
          end: DateTime(now.year, now.month + 1, 0),
        );
      case ReportPeriod.lastQuarter:
        final currentQuarterStartMonth =
            (((now.month - 1) / 3).floor() * 3) + 1;
        final lastQuarterStartMonth = currentQuarterStartMonth - 3;
        return DateTimeRange(
          start: DateTime(now.year, lastQuarterStartMonth, 1),
          end: DateTime(now.year, currentQuarterStartMonth, 0),
        );
      case ReportPeriod.thisYear:
        return DateTimeRange(
          start: DateTime(now.year, 1, 1),
          end: DateTime(now.year, now.month + 1, 0),
        );
      case ReportPeriod.lastYear:
        return DateTimeRange(
          start: DateTime(now.year - 1, 1, 1),
          end: DateTime(now.year - 1, 12, 31),
        );
      case ReportPeriod.last3Months:
        return DateTimeRange(
          start: DateTime(now.year, now.month - 2, 1),
          end: DateTime(now.year, now.month + 1, 0),
        );
      case ReportPeriod.last6Months:
        return DateTimeRange(
          start: DateTime(now.year, now.month - 5, 1),
          end: DateTime(now.year, now.month + 1, 0),
        );
      case ReportPeriod.last12Months:
        return DateTimeRange(
          start: DateTime(now.year, now.month - 11, 1),
          end: DateTime(now.year, now.month + 1, 0),
        );
      case ReportPeriod.custom:
        return DateTimeRange(
          start: DateTime(now.year, now.month, 1),
          end: DateTime(now.year, now.month + 1, 0),
        );
    }
  }
}
