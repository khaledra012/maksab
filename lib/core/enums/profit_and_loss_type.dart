enum ProfitAndLossType {
  income,
  costOfSales,
  grossMargin,
  operatingExpense,
  operatingProfit,
  otherIncome,
  nonOperatingExpense,
  netProfit,
}

ProfitAndLossType fromString(String value) {
  switch (value) {
    case 'INCOME':
      return ProfitAndLossType.income;
    case 'COST_OF_SALES':
    case 'COGS':
      return ProfitAndLossType.costOfSales;
    case 'GROSS_MARGIN':
      return ProfitAndLossType.grossMargin;
    case 'OPERATING_EXPENSE':
    case 'OPERATING_EXPENSES':
      return ProfitAndLossType.operatingExpense;
    case 'OPERATING_PROFIT':
      return ProfitAndLossType.operatingProfit;
    case 'OTHER_INCOME':
      return ProfitAndLossType.otherIncome;
    case 'NON_OPERATING_EXPENSE':
    case 'NON_OPERATING_EXPENSES':
      return ProfitAndLossType.nonOperatingExpense;
    case 'NET_PROFIT':
      return ProfitAndLossType.netProfit;
    default:
      throw Exception('Unknown ProfitAndLossType: $value');
  }
}

extension ProfitAndLossTypeX on ProfitAndLossType {
  String get label {
    switch (this) {
      case ProfitAndLossType.income:
        return 'الدخل';
      case ProfitAndLossType.costOfSales:
        return 'تكاليف المبيعات';
      case ProfitAndLossType.grossMargin:
        return 'مجمل الربح';
      case ProfitAndLossType.operatingExpense:
        return 'المصروفات التشغيلية';
      case ProfitAndLossType.operatingProfit:
        return 'الربح من الأعمال';
      case ProfitAndLossType.otherIncome:
        return 'إيرادات أخرى';
      case ProfitAndLossType.nonOperatingExpense:
        return 'مصروفات غير تشغيلية';
      case ProfitAndLossType.netProfit:
        return 'الربح الصافي';
    }
  }
}
