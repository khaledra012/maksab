class ReportConfigResponse {
  ReportConfigResponse({
    required this.message,
    required this.error,
    required this.status,
    required this.command,
    required this.code,
    required this.data,
  });

  final String? message;
  final bool? error;
  final String? status;
  final String? command;
  final num? code;
  final Data? data;

  factory ReportConfigResponse.fromJson(Map<String, dynamic> json) {
    return ReportConfigResponse(
      message: json["message"],
      error: json["error"],
      status: json["status"],
      command: json["command"],
      code: json["code"],
      data: json["data"] == null ? null : Data.fromJson(json["data"]),
    );
  }
}

class Data {
  Data({
    required this.financialStatements,
    required this.financialRatios,
    required this.aiAnalysis,
  });

  final List<AiAnalysis> financialStatements;
  final List<AiAnalysis> financialRatios;
  final List<AiAnalysis> aiAnalysis;

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      financialStatements:
          json["FinancialStatements"] == null
              ? []
              : List<AiAnalysis>.from(
                json["FinancialStatements"]!.map((x) => AiAnalysis.fromJson(x)),
              ),
      financialRatios:
          json["FinancialRatios"] == null
              ? []
              : List<AiAnalysis>.from(
                json["FinancialRatios"]!.map((x) => AiAnalysis.fromJson(x)),
              ),
      aiAnalysis:
          json["AiAnalysis"] == null
              ? []
              : List<AiAnalysis>.from(
                json["AiAnalysis"]!.map((x) => AiAnalysis.fromJson(x)),
              ),
    );
  }
}

class AiAnalysis {
  AiAnalysis({
    required this.providerKey,
    required this.reportKey,
    required this.allowedModels,
  });

  final String? providerKey;
  final String? reportKey;
  final AllowedModels? allowedModels;

  factory AiAnalysis.fromJson(Map<String, dynamic> json) {
    return AiAnalysis(
      providerKey: json["ProviderKey"],
      reportKey: json["ReportKey"],
      allowedModels:
          json["AllowedModels"] == null
              ? null
              : AllowedModels.fromJson(json["AllowedModels"]),
    );
  }
}

class AllowedModels {
  AllowedModels({
    required this.apiKey,
    required this.temperature,
    required this.assistantId,
  });

  final String? apiKey;
  final int? assistantId;
  final num? temperature;

  factory AllowedModels.fromJson(Map<String, dynamic> json) {
    return AllowedModels(
      apiKey: json["ApiKey"],
      temperature: json["Temperature"],
      assistantId: json["AssistantId"],
    );
  }
}
