import 'dart:convert';
import 'package:flutter/foundation.dart';

class AnalysisResult {
  final String summary;
  final double financialHealthScore; // 0.0 to 100.0
  final List<KeyIndicator> keyIndicators;
  final List<Insight> insights;
  final List<Recommendation> recommendations;
  final List<Alert> alerts;

  AnalysisResult({
    required this.summary,
    required this.financialHealthScore,
    required this.keyIndicators,
    required this.insights,
    required this.recommendations,
    required this.alerts,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    return AnalysisResult(
      summary: json['summary']?.toString() ?? '',
      financialHealthScore: parseDouble(json['financial_health_score']),
      keyIndicators:
          (json['key_indicators'] as List?)
              ?.map((e) => KeyIndicator.fromJson(e))
              .toList() ??
          [],
      insights:
          (json['insights'] as List?)
              ?.map((e) => Insight.fromJson(e))
              .toList() ??
          [],
      recommendations:
          (json['recommendations'] as List?)
              ?.map((e) => Recommendation.fromJson(e))
              .toList() ??
          [],
      alerts:
          (json['alerts'] as List?)?.map((e) => Alert.fromJson(e)).toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'summary': summary,
      'financial_health_score': financialHealthScore,
      'key_indicators': keyIndicators.map((e) => e.toJson()).toList(),
      'insights': insights.map((e) => e.toJson()).toList(),
      'recommendations': recommendations.map((e) => e.toJson()).toList(),
      'alerts': alerts.map((e) => e.toJson()).toList(),
    };
  }

  factory AnalysisResult.fromRawJson(String str) {
    try {
      String jsonStr = str.trim();

      // 1. Try to find markdown code blocks first
      if (jsonStr.contains('```json')) {
        jsonStr = jsonStr.split('```json')[1].split('```')[0].trim();
      } else if (jsonStr.contains('```')) {
        jsonStr = jsonStr.split('```')[1].split('```')[0].trim();
      }

      // 2. Extract the first { and the LAST } to handle cases with trailing garbage
      final firstBrace = jsonStr.indexOf('{');
      final lastBrace = jsonStr.lastIndexOf('}');
      if (firstBrace != -1 && lastBrace != -1 && lastBrace > firstBrace) {
        jsonStr = jsonStr.substring(firstBrace, lastBrace + 1);
      }

      return AnalysisResult.fromJson(json.decode(jsonStr));
    } catch (e) {
      debugPrint("AI Parsing Error: $e\nOriginal string: $str");
      // Fallback for non-JSON or malformed responses
      return AnalysisResult(
        summary:
            "Error parsing analysis. Please try again. Result received: \n\n$str",
        financialHealthScore: 0,
        keyIndicators: [],
        insights: [],
        recommendations: [],
        alerts: [
          Alert(message: "Could not parse detailed analysis.", type: "warning"),
        ],
      );
    }
  }
}

class KeyIndicator {
  final String label;
  final String value;
  final String status; // positive, negative, neutral

  KeyIndicator({
    required this.label,
    required this.value,
    required this.status,
  });

  factory KeyIndicator.fromJson(Map<String, dynamic> json) {
    return KeyIndicator(
      label: json['label']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
      status: json['status']?.toString() ?? 'neutral',
    );
  }

  Map<String, dynamic> toJson() => {
    'label': label,
    'value': value,
    'status': status,
  };
}

class Insight {
  final String title;
  final String description;
  final String type; // positive, warning, neutral

  Insight({required this.title, required this.description, required this.type});

  factory Insight.fromJson(Map<String, dynamic> json) {
    return Insight(
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      type: json['type']?.toString() ?? 'neutral',
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'type': type,
  };
}

class Recommendation {
  final String title;
  final String action;
  final String priority; // high, medium, low

  Recommendation({
    required this.title,
    required this.action,
    required this.priority,
  });

  factory Recommendation.fromJson(Map<String, dynamic> json) {
    return Recommendation(
      title: json['title']?.toString() ?? '',
      action: json['action']?.toString() ?? '',
      priority: json['priority']?.toString() ?? 'medium',
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'action': action,
    'priority': priority,
  };
}

class Alert {
  final String message;
  final String type; // warning, info, critical

  Alert({required this.message, required this.type});

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      message: json['message']?.toString() ?? '',
      type: json['type']?.toString() ?? 'info',
    );
  }

  Map<String, dynamic> toJson() => {'message': message, 'type': type};
}
