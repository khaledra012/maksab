class CashFlowParams {
  final String dateAfter;
  final String dateBefore;
  final String currency;

  CashFlowParams({
    required this.dateAfter,
    required this.dateBefore,
    required this.currency,
  });

  Map<String, dynamic> toQuery() {
    return {
      'date_after': dateAfter,
      'date_before': dateBefore,
      'currency': currency,
    };
  }
}
