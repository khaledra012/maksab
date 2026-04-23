import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:maksab/generated/LocaleKeys.g.dart';
import 'package:maksab/features/reports/data/models/balance_sheet_response.dart'
    as bs;

class BalanceSheetView extends StatelessWidget {
  final bs.BalanceSheetResponse response;
  final String currencyCode;

  static const double _accountWidth = 180.0;
  static const double _valueWidth = 110.0;

  const BalanceSheetView({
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
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [_buildTable(context), const SizedBox(height: 20)],
          ),
        ),
      ),
    );
  }

  Widget _buildTable(BuildContext context) {
    final double totalWidth =
        _accountWidth + (response.columns.length) * _valueWidth + 2;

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
          ...response.rows.map((row) => _buildRowGroup(context, row)),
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
                col.label,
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

  Widget _buildRowGroup(BuildContext context, bs.Row row) {
    return Column(
      children: [
        // Top Level Header (e.g., Asset, Liability)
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
                    fontSize: 14,
                    color: Color(0xFF2E6DA4),
                  ),
                ),
              ),
              ...response.columns.map(
                (_) => const SizedBox(
                  width: _valueWidth,
                  child: Text(
                    "-",
                    textAlign: TextAlign.right,
                    style: TextStyle(color: Color(0xFF2E6DA4)),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Children
        ...row.children.map((child) => _buildRowChild(context, child, 1)),
        // Summary
        if (row.summary != null)
          _buildSummaryRow(context, row.summary!.label, row.summary!.subTotals),
        const Divider(height: 1, color: Color(0xFFD1E3F1)),
      ],
    );
  }

  Widget _buildRowChild(BuildContext context, bs.RowChild child, int depth) {
    return Column(
      children: [
        // Sub-category Title
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Row(
            children: [
              SizedBox(
                width: _accountWidth - 32,
                child: Padding(
                  padding: EdgeInsets.only(left: 12.0 * depth),
                  child: Text(
                    child.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: Color(0xFF2E6DA4),
                    ),
                  ),
                ),
              ),
              ...response.columns.map(
                (_) => const SizedBox(
                  width: _valueWidth,
                  child: Text(
                    "-",
                    textAlign: TextAlign.right,
                    style: TextStyle(color: Color(0xFF2E6DA4)),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Child items or deeper children
        ...child.children.map((c) => _buildChildChild(context, c, depth + 1)),
        // Summary for this level
        _buildSummaryRow(
          context,
          child.summary.label,
          child.summary.subTotals,
          depth: depth,
        ),
      ],
    );
  }

  Widget _buildChildChild(
    BuildContext context,
    bs.ChildChild child,
    int depth,
  ) {
    return Column(
      children: [
        if (child.values.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            child: Row(
              children: [
                SizedBox(
                  width: _accountWidth - 32,
                  child: Padding(
                    padding: EdgeInsets.only(left: 12.0 * depth),
                    child: Text(
                      child.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ),
                ),
                ...child.values.map(
                  (val) => SizedBox(
                    width: _valueWidth,
                    child: Text(
                      _formatAmount(val),
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 11,
                        color: val < 0 ? Colors.red : const Color(0xFF333333),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        // Recursive children if any
        ...child.children.map((c) => _buildChildChild(context, c, depth + 1)),
        // Summary if any
        if (child.summary != null)
          _buildSummaryRow(
            context,
            child.summary!.label ?? '',
            child.summary!.subTotals,
            depth: depth,
          ),
      ],
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    List<num> values, {
    int depth = 0,
  }) {
    // Almost all summaries in the image are green
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9), // Light green
        border: Border.symmetric(
          horizontal: BorderSide(color: Colors.green.shade200, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _accountWidth - 32,
            child: Padding(
              padding: EdgeInsets.only(left: 12.0 * depth),
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Colors.green.shade800,
                ),
              ),
            ),
          ),
          ...values.map(
            (val) => SizedBox(
              width: _valueWidth,
              child: Text(
                _formatAmount(val),
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: val < 0 ? Colors.red : Colors.green.shade800,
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
