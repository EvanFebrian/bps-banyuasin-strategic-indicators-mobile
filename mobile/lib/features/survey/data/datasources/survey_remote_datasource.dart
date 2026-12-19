import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/survey_entity.dart';
import '../../domain/repositories/survey_repository.dart';

class SurveyRemoteDataSource implements SurveyRepository {
  const SurveyRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<SurveySummary> getSummary() async {
    final json = await _apiClient.get('/surveys/summary');
    final raw = json['data'];
    if (raw is! Map<String, dynamic>) {
      throw const ApiException(message: 'Format ringkasan survei tidak valid.');
    }
    return SurveySummary.fromJson(raw);
  }

  @override
  Future<void> submitSurvey(SurveySubmission submission) async {
    await _apiClient.post('/surveys', data: submission.toJson());
  }
}
