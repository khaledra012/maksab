import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tadween/core/widgets/spinner_loading.dart';
import 'package:tadween/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:tadween/features/reports/presentation/widgets/analysis_result_view.dart';
import 'package:tadween/generated/LocaleKeys.g.dart';

class SmartAnalysisLoading extends StatelessWidget {
  const SmartAnalysisLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SpinnerLoading(),
            const SizedBox(height: 16),
            Text(
              LocaleKeys.reports_general_analyzing_ai.tr(),
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              LocaleKeys.reports_general_take_moments.tr(),
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class SmartAnalysisSuccessWidget extends StatelessWidget {
  final ReportsSmartAnalysisSuccess state;
  final VoidCallback onBack;

  const SmartAnalysisSuccessWidget({
    super.key,
    required this.state,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF10B981)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                color: Color(0xFF10B981),
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                LocaleKeys.reports_ai_analysis_results.tr(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnalysisResultView(analysis: state.analysis, onBack: onBack),
        ],
      ),
    );
  }
}

class SmartAnalysisFailureWidget extends StatelessWidget {
  final ReportsSmartAnalysisFailure state;

  const SmartAnalysisFailureWidget({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final errorMsg = state.message;

    // Determine user-friendly content
    String userTitle = LocaleKeys.reports_general_analysis_failed.tr();
    String userBody = LocaleKeys.errorsMessage_something_went_wrong.tr();

    if (errorMsg.contains('401')) {
      userBody =
          "Permission denied: Unable to access AI analysis for this report.";
    } else if (errorMsg.contains('SocketException') ||
        errorMsg.contains('Network') ||
        errorMsg.contains('Connection') ||
        errorMsg.contains('dio')) {
      if (!errorMsg.contains('401')) {
        userBody = "Connection error. Please check your internet.";
      }
    }

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.error.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.error.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.warning_amber_rounded,
                color: theme.colorScheme.error,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userBody,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
