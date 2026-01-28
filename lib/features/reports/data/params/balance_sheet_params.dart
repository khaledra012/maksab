class BalanceSheetParams {
  final String date;
  final String currency;
  final int periodCount;

  const BalanceSheetParams({
    required this.date,
    required this.currency,
    required this.periodCount,
  });

  Map<String, dynamic> toQuery() {
    return {'date': date, 'currency': currency, 'period_count': periodCount};
  }
}
