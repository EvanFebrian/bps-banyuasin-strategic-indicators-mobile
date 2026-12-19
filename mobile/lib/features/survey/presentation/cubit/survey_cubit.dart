import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../domain/entities/survey_entity.dart';
import '../../domain/repositories/survey_repository.dart';

enum SurveySubmitStatus { initial, submitting, submitted, failure }

class SurveyState extends Equatable {
  const SurveyState({
    this.summary,
    this.isLoadingSummary = false,
    this.submitStatus = SurveySubmitStatus.initial,
    this.errorMessage,
  });

  final SurveySummary? summary;
  final bool isLoadingSummary;
  final SurveySubmitStatus submitStatus;
  final String? errorMessage;

  SurveyState copyWith({
    SurveySummary? summary,
    bool? isLoadingSummary,
    SurveySubmitStatus? submitStatus,
    String? errorMessage,
  }) {
    return SurveyState(
      summary: summary ?? this.summary,
      isLoadingSummary: isLoadingSummary ?? this.isLoadingSummary,
      submitStatus: submitStatus ?? this.submitStatus,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        summary,
        isLoadingSummary,
        submitStatus,
        errorMessage,
      ];
}

class SurveyCubit extends Cubit<SurveyState> {
  SurveyCubit(this._repository) : super(const SurveyState());

  final SurveyRepository _repository;

  Future<void> loadSummary() async {
    emit(state.copyWith(isLoadingSummary: true));
    try {
      final summary = await _repository.getSummary();
      emit(state.copyWith(summary: summary, isLoadingSummary: false));
    } catch (_) {
      emit(state.copyWith(isLoadingSummary: false));
    }
  }

  Future<void> submit(SurveySubmission submission) async {
    emit(state.copyWith(
      submitStatus: SurveySubmitStatus.submitting,
      errorMessage: null,
    ));
    try {
      await _repository.submitSurvey(submission);
      final summary = await _repository.getSummary();
      emit(state.copyWith(
        submitStatus: SurveySubmitStatus.submitted,
        summary: summary,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        submitStatus: SurveySubmitStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        submitStatus: SurveySubmitStatus.failure,
        errorMessage: 'Gagal mengirim survei kepuasan. Silakan coba lagi.',
      ));
    }
  }

  void resetSubmitStatus() {
    emit(state.copyWith(
      submitStatus: SurveySubmitStatus.initial,
      errorMessage: null,
    ));
  }
}
