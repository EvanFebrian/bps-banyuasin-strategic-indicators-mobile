import '../entities/survey_entity.dart';

abstract class SurveyRepository {
  Future<SurveySummary> getSummary();
  Future<void> submitSurvey(SurveySubmission submission);
}
