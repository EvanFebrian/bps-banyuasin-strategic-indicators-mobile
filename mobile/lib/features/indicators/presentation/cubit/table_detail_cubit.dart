import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../domain/entities/indicator_entities.dart';
import '../../domain/repositories/indicators_repository.dart';

enum TableDetailStatus { initial, loading, success, failure }

enum TableViewMode { table, chart, guide }

class TableDetailState extends Equatable {
  const TableDetailState({
    this.status = TableDetailStatus.initial,
    this.table,
    this.viewMode = TableViewMode.table,
    this.isBookmarked = false,
    this.fromCache = false,
    this.errorMessage,
  });

  final TableDetailStatus status;
  final StatTableDetail? table;
  final TableViewMode viewMode;
  final bool isBookmarked;
  final bool fromCache;
  final String? errorMessage;

  TableDetailState copyWith({
    TableDetailStatus? status,
    StatTableDetail? table,
    TableViewMode? viewMode,
    bool? isBookmarked,
    bool? fromCache,
    String? errorMessage,
  }) {
    return TableDetailState(
      status: status ?? this.status,
      table: table ?? this.table,
      viewMode: viewMode ?? this.viewMode,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      fromCache: fromCache ?? this.fromCache,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        table,
        viewMode,
        isBookmarked,
        fromCache,
        errorMessage,
      ];
}

class TableDetailCubit extends Cubit<TableDetailState> {
  TableDetailCubit(this._repository) : super(const TableDetailState());

  final IndicatorsRepository _repository;

  Future<void> loadTable(String tableId) async {
    emit(state.copyWith(status: TableDetailStatus.loading));
    try {
      final res = await _repository.getTableDetail(tableId);
      final saved = _repository.isBookmarked(tableId);
      emit(state.copyWith(
        status: TableDetailStatus.success,
        table: res.data,
        isBookmarked: saved,
        fromCache: res.fromCache,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: TableDetailStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: TableDetailStatus.failure,
        errorMessage: 'Gagal memuat detail tabel statistik.',
      ));
    }
  }

  void setViewMode(TableViewMode mode) {
    emit(state.copyWith(viewMode: mode));
  }

  Future<void> toggleBookmark() async {
    final tableId = state.table?.id;
    if (tableId == null) return;
    final nowSaved = await _repository.toggleBookmark(tableId);
    emit(state.copyWith(isBookmarked: nowSaved));
  }
}
