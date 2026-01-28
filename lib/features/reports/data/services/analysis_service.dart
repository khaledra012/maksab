import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/features/reports/data/models/analysis_result_model.dart';

@lazySingleton
class AnalysisService {
  final Dio dio = Dio();
  final String _baseUrl = 'https://api.openai.com/v1/chat/completions';

  Future<AnalysisResult> analyzeFinancialData({
    required String reportType,
    required String financialData,
    required String languageCode,
    required String apiKey,
    int? assistantId,
    num? temperature,
  }) async {
    final bool isArabic = languageCode == 'ar';
    final String responseLanguage = isArabic ? 'Arabic' : 'English';
    try {
      final response = await dio.post(
        _baseUrl,
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          "model": "gpt-4o-mini",
          if (assistantId != null) "assistant_id": assistantId,
          "temperature": temperature ?? 1,
          "response_format": {"type": "json_object"},
          "messages": [
            {
              "role": "system",
              "content":
                  """You are an expert financial analyst. Analyze the provided financial data and return the result EXCLUSIVELY in JSON format.
DO NOT include any conversational text, preamble, or markdown code blocks in your response. The response must be a single valid JSON object.

The JSON must strictly contain the following fields:
- summary: A general summary of the analysis.
- financial_health_score: Financial health score from 0 to 100 as a number.
- key_indicators: List of financial indicators {label, value, status: "positive"|"negative"|"neutral"}.
- insights: List of analytical insights {title, description, type: "positive"|"warning"|"neutral"}.
- recommendations: List of recommendations {title, action, priority: "high"|"medium"|"low"}.
- alerts: List of alerts {message, type: "warning"|"info"|"critical"}.

The value for 'summary' and all other text fields MUST be in $responseLanguage.""",
            },
            {
              "role": "user",
              "content":
                  isArabic
                      ? "\nحلل البيانات المالية التالية لاستخراج التقرير:\n\nالنوع: $reportType\n$financialData"
                      : "\nAnalyze the following financial data to extract the report:\n\nType: $reportType\n$financialData",
            },
          ],
        },
      );
      if (response.statusCode == 200) {
        final content = response.data['choices'][0]['message']['content'];
        return AnalysisResult.fromRawJson(content);
      } else {
        throw Exception('Failed to get AI analysis: ${response.statusMessage}');
      }
    } catch (e) {
      throw Exception('OpenAI API Error: $e');
    }
  }
}
