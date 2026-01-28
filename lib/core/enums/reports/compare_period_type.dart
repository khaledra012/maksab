import 'package:easy_localization/easy_localization.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

enum ComparePeriod {
  none,
  previous1,
  previous2,
  previous3,
  previous4,
  previous5,
  previous6,
  previous7,
  previous8,
  previous9,
  previous10,
  previous11,
}

extension ComparePeriodExtension on ComparePeriod {
  String get localizedName {
    if (this == ComparePeriod.none) {
      return LocaleKeys.reports_advanced_no_comparison.tr();
    }
    return LocaleKeys.reports_advanced_previous_period.tr(
      args: [count.toString()],
    );
  }

  String get arabicName {
    switch (this) {
      case ComparePeriod.none:
        return 'بدون مقارنة';
      case ComparePeriod.previous1:
        return 'الفترة السابقة 1';
      case ComparePeriod.previous2:
        return 'الفترة السابقة 2';
      case ComparePeriod.previous3:
        return 'الفترة السابقة 3';
      case ComparePeriod.previous4:
        return 'الفترة السابقة 4';
      case ComparePeriod.previous5:
        return 'الفترة السابقة 5';
      case ComparePeriod.previous6:
        return 'الفترة السابقة 6';
      case ComparePeriod.previous7:
        return 'الفترة السابقة 7';
      case ComparePeriod.previous8:
        return 'الفترة السابقة 8';
      case ComparePeriod.previous9:
        return 'الفترة السابقة 9';
      case ComparePeriod.previous10:
        return 'الفترة السابقة 10';
      case ComparePeriod.previous11:
        return 'الفترة السابقة 11';
    }
  }

  String get englishName {
    switch (this) {
      case ComparePeriod.none:
        return 'No Comparison';
      case ComparePeriod.previous1:
        return 'Previous Period 1';
      case ComparePeriod.previous2:
        return 'Previous Period 2';
      case ComparePeriod.previous3:
        return 'Previous Period 3';
      case ComparePeriod.previous4:
        return 'Previous Period 4';
      case ComparePeriod.previous5:
        return 'Previous Period 5';
      case ComparePeriod.previous6:
        return 'Previous Period 6';
      case ComparePeriod.previous7:
        return 'Previous Period 7';
      case ComparePeriod.previous8:
        return 'Previous Period 8';
      case ComparePeriod.previous9:
        return 'Previous Period 9';
      case ComparePeriod.previous10:
        return 'Previous Period 10';
      case ComparePeriod.previous11:
        return 'Previous Period 11';
    }
  }

  int get count {
    switch (this) {
      case ComparePeriod.none:
        return 0;
      case ComparePeriod.previous1:
        return 1;
      case ComparePeriod.previous2:
        return 2;
      case ComparePeriod.previous3:
        return 3;
      case ComparePeriod.previous4:
        return 4;
      case ComparePeriod.previous5:
        return 5;
      case ComparePeriod.previous6:
        return 6;
      case ComparePeriod.previous7:
        return 7;
      case ComparePeriod.previous8:
        return 8;
      case ComparePeriod.previous9:
        return 9;
      case ComparePeriod.previous10:
        return 10;
      case ComparePeriod.previous11:
        return 11;
    }
  }
}
