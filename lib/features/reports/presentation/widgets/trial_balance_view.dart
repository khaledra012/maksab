// ignore_for_file: unnecessary_import

import 'package:easy_localization/easy_localization.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tadween/features/reports/data/models/trial_balance_response.dart'
    as tb;

class TrialBalanceView extends StatefulWidget {
  final tb.TrialBalanceResponse response;
  final String currencyCode;

  const TrialBalanceView({
    super.key,
    required this.response,
    required this.currencyCode,
  });

  @override
  State<TrialBalanceView> createState() => _TrialBalanceViewState();
}

class _TrialBalanceViewState extends State<TrialBalanceView> {
  static const double _labelWidth = 180.0;
  static const double _codeWidth = 80.0;
  static const double _valueWidth = 125.0;
  final ScrollController _horizontalController = ScrollController();
  final ScrollController _verticalController = ScrollController();

  List<dynamic> _flatItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _flattenData();
  }

  @override
  void didUpdateWidget(covariant TrialBalanceView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.response != widget.response) {
      _flattenData();
    }
  }

  Future<void> _flattenData() async {
    setState(() => _isLoading = true);
    // Allow the UI to render the loading state
    await Future.delayed(const Duration(milliseconds: 50));

    final List<dynamic> newParams = [];
    for (var row in widget.response.rows) {
      newParams.add(row); // tb.Row
      for (var child in row.children) {
        newParams.add(child); // tb.RowChild
        newParams.addAll(child.children); // tb.ChildChild
      }
    }

    if (mounted) {
      setState(() {
        _flatItems = newParams;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _horizontalController.dispose();
    _verticalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (widget.response.rows.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text(LocaleKeys.reports_general_no_data.tr()),
        ),
      );
    }

    const double totalWidth = _labelWidth + _codeWidth + (_valueWidth * 4) + 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        return Scrollbar(
          controller: _horizontalController,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _horizontalController,
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: totalWidth,
              height: constraints.maxHeight,
              child: Column(
                children: [
                  _buildHeader(context),
                  Expanded(
                    child: ListView.builder(
                      controller: _verticalController,
                      itemCount:
                          _flatItems.length +
                          (widget.response.summary?.totals != null ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _flatItems.length) {
                          return _buildFinalTotals(
                            context,
                            widget.response.summary!.totals!,
                          );
                        }
                        final item = _flatItems[index];
                        if (item is tb.Row) {
                          return _buildRowGroup(context, item);
                        } else if (item is tb.RowChild) {
                          return _buildRowChild(context, item, 1);
                        } else if (item is tb.ChildChild) {
                          return _buildLeafRow(context, item, 2);
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
          SizedBox(
            width: _labelWidth - 32,
            child: Text(
              LocaleKeys.reports_trial_balance_headers_label.tr(),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          SizedBox(
            width: _codeWidth,
            child: Text(
              LocaleKeys.reports_trial_balance_headers_code.tr(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          _buildHeaderText(
            LocaleKeys.reports_trial_balance_headers_credit.tr(),
          ),
          _buildHeaderText(LocaleKeys.reports_trial_balance_headers_debit.tr()),
          _buildHeaderText(
            LocaleKeys.reports_trial_balance_headers_opening_balance.tr(),
          ),
          _buildHeaderText(
            LocaleKeys.reports_trial_balance_headers_running_balance.tr(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderText(String text) {
    return SizedBox(
      width: _valueWidth,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: Text(
          text,
          textAlign: TextAlign.right,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  Widget _buildRowGroup(BuildContext context, tb.Row row) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
          color: const Color(0xFFF1F6FA),
          child: Row(
            children: [
              SizedBox(
                width: _labelWidth - 32,
                child: Text(
                  row.label ?? '',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF2E6DA4),
                  ),
                ),
              ),
              const SizedBox(
                width: _codeWidth,
                child: Text(
                  "-",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ..._buildValueCells(row.summary?.totals, isBold: true),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFD1E3F1)),
      ],
    );
  }

  Widget _buildRowChild(BuildContext context, tb.RowChild child, int depth) {
    if ((child.label ?? '').isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: const Color(0xFFF8FAFC),
      child: Row(
        children: [
          SizedBox(
            width: _labelWidth - 32,
            child: Padding(
              padding: EdgeInsets.only(left: 12.0 * depth),
              child: Text(
                child.label!,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Color(0xFF4A6984),
                ),
              ),
            ),
          ),
          const SizedBox(
            width: _codeWidth,
            child: Text(
              "-",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ..._buildValueCells(
            child.summary?.totals,
            isBold: true,
            color: const Color(0xFF4A6984),
          ),
        ],
      ),
    );
  }

  Widget _buildLeafRow(BuildContext context, tb.ChildChild leaf, int depth) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFEDF2F7), width: 0.5),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: _labelWidth - 32,
            child: Padding(
              padding: EdgeInsets.only(left: 12.0 * depth),
              child: Text(
                leaf.label ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
              ),
            ),
          ),
          SizedBox(
            width: _codeWidth,
            child: Text(
              leaf.code ?? '-',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
            ),
          ),
          _buildValueCell(leaf.creditToBcy),
          _buildValueCell(leaf.debitToBcy),
          _buildValueCell(leaf.openingBalanceToBcy),
          _buildValueCell(leaf.runningBalanceToBcy),
        ],
      ),
    );
  }

  Widget _buildFinalTotals(BuildContext context, tb.Totals totals) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      color: const Color(0xFFF1F6FA),
      child: Row(
        children: [
          SizedBox(
            width: _labelWidth - 32,
            child: Text(
              LocaleKeys.reports_general_totals.tr(),
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 14,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(
            width: _codeWidth,
            child: Text(
              "-",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ..._buildValueCells(totals, isBold: true, color: Colors.black),
        ],
      ),
    );
  }

  List<Widget> _buildValueCells(
    tb.Totals? totals, {
    bool isBold = false,
    Color? color,
  }) {
    if (totals == null) {
      return List.generate(
        4,
        (_) => SizedBox(
          width: _valueWidth,
          child: const Text(
            "-",
            textAlign: TextAlign.right,
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }
    return [
      _buildValueCell(totals.creditToBcy, isBold: isBold, color: color),
      _buildValueCell(totals.debitToBcy, isBold: isBold, color: color),
      _buildValueCell(totals.openingBalanceToBcy, isBold: isBold, color: color),
      _buildValueCell(totals.runningBalanceToBcy, isBold: isBold, color: color),
    ];
  }

  Widget _buildValueCell(num? value, {bool isBold = false, Color? color}) {
    return SizedBox(
      width: _valueWidth,
      child: Text(
        _formatAmount(value),
        textAlign: TextAlign.right,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          color:
              (value ?? 0) < 0
                  ? Colors.red
                  : (color ?? const Color(0xFF333333)),
        ),
      ),
    );
  }

  String _formatAmount(num? value) {
    if (value == null || value == 0) return "0.00 ${widget.currencyCode}";
    final formatted = NumberFormat("#,##0.00", "en_US").format(value);
    return "$formatted ${widget.currencyCode}";
  }
}
