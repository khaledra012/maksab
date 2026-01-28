import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tadween/core/widgets/spinner_loading.dart';
import 'package:tadween/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:tadween/features/reports/presentation/helpers/currency.dart';
import 'package:tadween/features/reports/presentation/widgets/balance_sheet_view.dart';
import 'package:tadween/features/reports/presentation/widgets/cash_flow_view.dart';
import 'package:tadween/features/reports/presentation/widgets/profit_and_loss_view.dart';
import 'package:tadween/features/reports/presentation/widgets/trial_balance_view.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class ReportContentBuilder extends StatelessWidget {
  final Currency selectedCurrency;

  const ReportContentBuilder({super.key, required this.selectedCurrency});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportsCubit, ReportsState>(
      builder: (context, state) {
        if (state is ReportsLoading ||
            state is ProfitLossLoading ||
            state is BalanceSheetLoading ||
            state is CashFlowLoading ||
            state is TrialBalanceLoading) {
          return const SizedBox(
            height: 200,
            child: Center(child: SpinnerLoading()),
          );
        }
        if (state is TrialBalanceSuccess) {
          return TrialBalanceView(
            response: state.response,
            currencyCode: selectedCurrency.code,
          );
        }
        if (state is ProfitLossSuccess) {
          return ProfitAndLossView(
            response: state.response,
            currencyCode: selectedCurrency.code,
          );
        }
        if (state is CashFlowSuccess) {
          return CashFlowView(
            response: state.response,
            currencyCode: selectedCurrency.code,
          );
        }
        if (state is BalanceSheetSuccess) {
          return BalanceSheetView(
            response: state.response,
            currencyCode: selectedCurrency.code,
          );
        }

        if (state is ReportsFailure) {
          return SizedBox(
            height: 200,
            child: Center(
              child: Text(
                '${LocaleKeys.errorsMessage_something_went_wrong.tr()}: ${state.message}',
              ),
            ),
          );
        }
        if (state.toString().contains("Failure")) {
          return SizedBox(
            height: 200,
            child: Center(child: Text(LocaleKeys.reports_failed_to_load.tr())),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
