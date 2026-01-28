class ProfitAndLossParams {
  final String dateAfter;
  final String dateBefore;
  final String currency;
  final int periodCount;

  const ProfitAndLossParams({
    required this.dateAfter,
    required this.dateBefore,
    required this.currency,
    required this.periodCount,
  });

  Map<String, dynamic> toQuery() {
    return {
      'date_after': dateAfter,
      'date_before': dateBefore,
      'currency': currency,
      'period_count': periodCount,
    };
  }
}
