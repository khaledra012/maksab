import 'package:equatable/equatable.dart';
import 'package:tadween/core/enums/reports/wafeq_report_key.dart';

class ReportCapability extends Equatable {
  final WafeqReportKey key;
  final Object
  frontendType; // BasicReportType, AdvancedReportType, or DiagnosticReportType
  final String? apiKey;
  final int? assistantId;
  final num? temperature;
  final bool isEnabled;

  const ReportCapability({
    required this.key,
    required this.frontendType,
    this.apiKey,
    this.assistantId,
    this.temperature,
    this.isEnabled = true,
  });

  @override
  List<Object?> get props => [
    key,
    frontendType,
    apiKey,
    assistantId,
    temperature,
    isEnabled,
  ];
}
