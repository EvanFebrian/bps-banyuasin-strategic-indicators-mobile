import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../domain/entities/indicator_entities.dart';
import '../../domain/repositories/indicators_repository.dart';

enum IndicatorsStatus { initial, loading, success, failure }

class IndicatorsState extends Equatable {
  const IndicatorsState({
    this.status = IndicatorsStatus.initial,
    this.indicators = const [],
    this.tables = const [],
    this.bookmarkedIds = const {},
    this.selectedCategory = 'Semua',
    this.searchQuery = '',
    this.fromCache = false,
    this.errorMessage,
  });

  final IndicatorsStatus status;
  final List<StrategicIndicator> indicators;
  final List<StatTableSummary> tables;
  final Set<String> bookmarkedIds;
  final String selectedCategory;
  final String searchQuery;
  final bool fromCache;
  final String? errorMessage;

  static const List<String> categories = [
    'Semua',
    'Tersimpan',
    'Kependudukan',
    'Sosial',
    'Ekonomi',
  ];

  IndicatorsState copyWith({
    IndicatorsStatus? status,
    List<StrategicIndicator>? indicators,
    List<StatTableSummary>? tables,
    Set<String>? bookmarkedIds,
    String? selectedCategory,
    String? searchQuery,
    bool? fromCache,
    String? errorMessage,
  }) {
    return IndicatorsState(
      status: status ?? this.status,
      indicators: indicators ?? this.indicators,
      tables: tables ?? this.tables,
      bookmarkedIds: bookmarkedIds ?? this.bookmarkedIds,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      fromCache: fromCache ?? this.fromCache,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        indicators,
        tables,
        bookmarkedIds,
        selectedCategory,
        searchQuery,
        fromCache,
        errorMessage,
      ];
}

class IndicatorsCubit extends Cubit<IndicatorsState> {
  IndicatorsCubit(this._repository) : super(const IndicatorsState());

  final IndicatorsRepository _repository;

  Future<void> loadAll() async {
    emit(state.copyWith(status: IndicatorsStatus.loading));
    try {
      final bookmarks = _repository.getBookmarkedIds();
      final indicatorsRes = await _repository.getIndicators();
      final queryCategory = state.selectedCategory == 'Tersimpan'
          ? 'Semua'
          : state.selectedCategory;
      final tablesRes = await _repository.getTables(
        category: queryCategory,
        keyword: state.searchQuery,
      );
      final filteredTables = state.selectedCategory == 'Tersimpan'
          ? tablesRes.data.where((t) => bookmarks.contains(t.id)).toList()
          : tablesRes.data;
      emit(state.copyWith(
        status: IndicatorsStatus.success,
        indicators: indicatorsRes.data,
        tables: filteredTables,
        bookmarkedIds: bookmarks,
        fromCache: indicatorsRes.fromCache || tablesRes.fromCache,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: IndicatorsStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: IndicatorsStatus.failure,
        errorMessage: 'Gagal memuat indikator strategis BPS Banyuasin.',
      ));
    }
  }

  Future<void> selectCategory(String category) async {
    emit(state.copyWith(selectedCategory: category));
    await _reloadTables();
  }

  Future<void> search(String query) async {
    emit(state.copyWith(searchQuery: query));
    await _reloadTables();
  }

  Future<void> refreshBookmarks() async {
    final bookmarks = _repository.getBookmarkedIds();
    emit(state.copyWith(bookmarkedIds: bookmarks));
    if (state.selectedCategory == 'Tersimpan') {
      await _reloadTables();
    }
  }

  Future<void> _reloadTables() async {
    try {
      final bookmarks = _repository.getBookmarkedIds();
      final queryCategory = state.selectedCategory == 'Tersimpan'
          ? 'Semua'
          : state.selectedCategory;
      final res = await _repository.getTables(
        category: queryCategory,
        keyword: state.searchQuery,
      );
      final filteredTables = state.selectedCategory == 'Tersimpan'
          ? res.data.where((t) => bookmarks.contains(t.id)).toList()
          : res.data;
      emit(state.copyWith(
        status: IndicatorsStatus.success,
        tables: filteredTables,
        bookmarkedIds: bookmarks,
        fromCache: res.fromCache,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: IndicatorsStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: IndicatorsStatus.failure,
        errorMessage: 'Gagal memfilter daftar tabel.',
      ));
    }
  }
}
