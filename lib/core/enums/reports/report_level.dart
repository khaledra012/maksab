import 'package:easy_localization/easy_localization.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:flutter/material.dart';

enum ReportLevel { basic, advanced, diagnostic }

extension ReportLevelExtension on ReportLevel {
  String get arabicName {
    switch (this) {
      case ReportLevel.basic:
        return 'تقارير أساسية';
      case ReportLevel.advanced:
        return 'تقارير متقدمة';
      case ReportLevel.diagnostic:
        return 'تقارير تشخيصية';
    }
  }

  String get englishName => localizedName;

  String get localizedName {
    switch (this) {
      case ReportLevel.basic:
        return LocaleKeys.reports_level_basic.tr();
      case ReportLevel.advanced:
        return LocaleKeys.reports_level_advanced.tr();
      case ReportLevel.diagnostic:
        return LocaleKeys.reports_level_diagnostic.tr();
    }
  }

  IconData get icon {
    switch (this) {
      case ReportLevel.basic:
        return Icons.bar_chart_outlined;
      case ReportLevel.advanced:
        return Icons.settings_outlined;
      case ReportLevel.diagnostic:
        return Icons.query_stats_outlined;
    }
  }
}
