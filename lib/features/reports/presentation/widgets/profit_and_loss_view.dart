// ignore_for_file: unnecessary_import

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:maksab/features/reports/data/models/profit_and_loss_reposne.dart'
    as pl;
import 'package:maksab/generated/lib/generated/LocaleKeys.g.dart';

class ProfitAndLossView extends StatelessWidget {
  final pl.ProfitAndLossResponse response;
  final String currencyCode;

  static const double _accountWidth = 180.0;
  static const double _valueWidth = 110.0;

  const ProfitAndLossView({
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
          child: Text(
            LocaleKeys.reports_general_no_data_available_for_this_period.tr(),
          ),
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
          _buildNetProfit(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: const BoxDecoration(
        color: Color(0xFF2E6DA4), // Darker blue from image
        borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _accountWidth - 32, // Adjusting for padding
            child: Text(
              LocaleKeys.reports_account.tr(),
              style: const TextStyle(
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

  Widget _buildCategoryGroup(BuildContext context, pl.Row row) {
    return Column(
      children: [
        // Category Title (e.g., Income)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          color: const Color(0xFFF0F5F9), // Very light blue from image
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
        // Child Accounts
        ...row.children.map((child) => _buildChildItem(context, child)),
        // Summary Row (e.g., Total Income)
        if (row.summary != null)
          _buildSummaryRow(context, row.summary!, row.label ?? ''),
        const Divider(height: 1, color: Color(0xFFD1E3F1)),
      ],
    );
  }

  Widget _buildChildItem(
    BuildContext context,
    pl.Child child, {
    int depth = 1,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Row(
            children: [
              SizedBox(
                width: _accountWidth - 32,
                child: Padding(
                  padding: EdgeInsets.only(left: 16.0 * depth),
                  child: Text(
                    child.label ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color:
                          depth == 1
                              ? const Color(0xFF666666)
                              : const Color(0xFF888888),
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
                      fontSize: 12,
                      color: val < 0 ? Colors.red : const Color(0xFF333333),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (child.children.isNotEmpty)
          ...child.children.whereType<pl.Child>().map(
            (c) => _buildChildItem(context, c, depth: depth + 1),
          ),
      ],
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    pl.RowSummary summary,
    String parentLabel,
  ) {
    bool isNetProfit =
        parentLabel.toLowerCase().contains(
          LocaleKeys.reports_net_profit.tr(),
        ) ||
        (summary.label ?? '').toLowerCase().contains(
          LocaleKeys.reports_net_profit.tr(),
        );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: isNetProfit ? const Color(0xFFE8F5E9) : const Color(0xFFE8F1F8),
        border:
            isNetProfit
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
                    isNetProfit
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
                          : (isNetProfit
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

  Widget _buildNetProfit(BuildContext context) {
    return const SizedBox.shrink();
  }

  String _formatAmount(num? value) {
    if (value == null || value == 0) return "0.00 $currencyCode";
    final formatted = NumberFormat("#,##0.00", "en_US").format(value);
    return "$formatted $currencyCode";
  }
}
