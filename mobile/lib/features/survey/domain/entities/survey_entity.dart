import 'package:equatable/equatable.dart';

class SurveySubmission extends Equatable {
  const SurveySubmission({
    this.respondentName,
    this.respondentEmail,
    required this.serviceUsed,
    required this.ratingOverall,
    required this.ratingDataQuality,
    required this.ratingServiceSpeed,
    required this.ratingEaseOfAccess,
    this.feedback,
  });

  final String? respondentName;
  final String? respondentEmail;
  final String serviceUsed;
  final int ratingOverall;
  final int ratingDataQuality;
  final int ratingServiceSpeed;
  final int ratingEaseOfAccess;
  final String? feedback;

  Map<String, dynamic> toJson() => {
        if (respondentName != null && respondentName!.trim().isNotEmpty)
          'respondent_name': respondentName!.trim(),
        if (respondentEmail != null && respondentEmail!.trim().isNotEmpty)
          'respondent_email': respondentEmail!.trim(),
        'service_used': serviceUsed,
        'rating_overall': ratingOverall,
        'rating_data_quality': ratingDataQuality,
        'rating_service_speed': ratingServiceSpeed,
        'rating_ease_of_access': ratingEaseOfAccess,
        if (feedback != null && feedback!.trim().isNotEmpty)
          'feedback': feedback!.trim(),
      };

  @override
  List<Object?> get props => [
        respondentName,
        respondentEmail,
        serviceUsed,
        ratingOverall,
        ratingDataQuality,
        ratingServiceSpeed,
        ratingEaseOfAccess,
        feedback,
      ];
}

class SurveySummary extends Equatable {
  const SurveySummary({
    required this.totalResponses,
    required this.avgOverall,
    required this.avgDataQuality,
    required this.avgServiceSpeed,
    required this.avgEaseOfAccess,
  });

  final int totalResponses;
  final double avgOverall;
  final double avgDataQuality;
  final double avgServiceSpeed;
  final double avgEaseOfAccess;

  factory SurveySummary.fromJson(Map<String, dynamic> json) {
    double toDouble(dynamic val) {
      if (val is num) return val.toDouble();
      return double.tryParse(val?.toString() ?? '') ?? 0;
    }

    return SurveySummary(
      totalResponses: (json['total_responses'] as num?)?.toInt() ?? 0,
      avgOverall: toDouble(json['avg_overall']),
      avgDataQuality: toDouble(json['avg_data_quality']),
      avgServiceSpeed: toDouble(json['avg_service_speed']),
      avgEaseOfAccess: toDouble(json['avg_ease_of_access']),
    );
  }

  @override
  List<Object?> get props => [
        totalResponses,
        avgOverall,
        avgDataQuality,
        avgServiceSpeed,
        avgEaseOfAccess,
      ];
}
