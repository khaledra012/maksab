import 'package:flutter/material.dart';import 'package:easy_localization/easy_localization.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/features/reports/data/models/cash_flow_response.dart'
    as cf;

class CashFlowView extends StatelessWidget {
  final cf.CashFlowResponse response;
  final String currencyCode;

  static const double _accountWidth = 180.0;
  static const double _valueWidth = 110.0;

  const CashFlowView({
    super.key,
    required this.response,
    required this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    if (response.rows.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text(LocaleKeys.reports_general_no_data.tr()),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [_buildTable(context), const SizedBox(height: 20)],
        ),
      ),
    );
  }

  Widget _buildTable(BuildContext context) {
    final double totalWidth =
        _accountWidth + (response.columns.length + 1) * _valueWidth + 2;

    return Container(
      width: totalWidth,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.blue.shade100, width: 1),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          ...response.rows.map((row) => _buildCategoryGroup(context, row)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: const BoxDecoration(
        color: Color(0xFF2E6DA4),
        borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: _accountWidth - 32,
            child: Text(
              'ACCOUNT',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          ...response.columns.map(
            (col) => SizedBox(
              width: _valueWidth,
              child: Text(
                col.label ?? '',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryGroup(BuildContext context, cf.Row row) {
    return Column(
      children: [
        // Category Title
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          color: const Color(0xFFF0F5F9),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  row.label ?? '',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF333333),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Rows
        ...row.children.map((child) => _buildChildItem(context, child)),
        // Summary
        if (row.summary != null)
          _buildSummaryRow(context, row.summary!, row.label ?? ''),
        const Divider(height: 1, color: Color(0xFFD1E3F1)),
      ],
    );
  }

  Widget _buildChildItem(BuildContext context, cf.Child child) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        children: [
          SizedBox(
            width: _accountWidth - 32,
            child: Text(
              child.label ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
            ),
          ),
          ...child.values.map(
            (val) => SizedBox(
              width: _valueWidth,
              child: Text(
                _formatAmount(val),
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 12,
                  color: val < 0 ? Colors.red : const Color(0xFF333333),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    cf.RowSummary summary,
    String parentLabel,
  ) {
    bool isFreeCashFlow =
        parentLabel.toLowerCase().contains("free cash flow") ||
        (summary.label ?? '').toLowerCase().contains("free cash flow");

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color:
            isFreeCashFlow ? const Color(0xFFE8F5E9) : const Color(0xFFE8F1F8),
        border:
            isFreeCashFlow
                ? Border.all(color: Colors.green.shade600, width: 1.5)
                : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: _accountWidth - 32,
            child: Text(
              summary.label ?? '',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color:
                    isFreeCashFlow
                        ? Colors.green.shade800
                        : const Color(0xFF333333),
              ),
            ),
          ),
          ...summary.subTotals.map(
            (val) => SizedBox(
              width: _valueWidth,
              child: Text(
                _formatAmount(val),
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color:
                      val < 0
                          ? Colors.red
                          : (isFreeCashFlow
                              ? Colors.green.shade800
                              : const Color(0xFF333333)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatAmount(num? value) {
    if (value == null || value == 0) return "0.00 $currencyCode";
    final formatted = NumberFormat("#,##0.00", "en_US").format(value);
    return "$formatted $currencyCode";
  }
}
