class DateAndCurrencyParams {
  final String fromDate;
  final String toDate;
  final String? currency;

  const DateAndCurrencyParams({
    required this.fromDate,
    required this.toDate,
    this.currency,
  });

  Map<String, dynamic> toJson() {
    return {'from_date': fromDate, 'to_date': toDate, 'currency': currency};
  }
}
