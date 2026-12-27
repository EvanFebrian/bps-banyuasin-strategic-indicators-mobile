import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../domain/entities/publication_item.dart';
import '../../domain/repositories/publications_repository.dart';

enum PublicationsStatus { initial, loading, success, failure }

class PublicationsState extends Equatable {
  const PublicationsState({
    this.status = PublicationsStatus.initial,
    this.allItems = const [],
    this.items = const [],
    this.searchQuery = '',
    this.selectedYear = 'Semua',
    this.fromCache = false,
    this.errorMessage,
  });

  final PublicationsStatus status;
  final List<PublicationItem> allItems;
  final List<PublicationItem> items;
  final String searchQuery;
  final String selectedYear;
  final bool fromCache;
  final String? errorMessage;

  List<String> get availableYears {
    final years = allItems
        .map((item) => item.releaseYear)
        .where((y) => y.isNotEmpty)
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));
    return ['Semua', ...years];
  }

  PublicationsState copyWith({
    PublicationsStatus? status,
    List<PublicationItem>? allItems,
    List<PublicationItem>? items,
    String? searchQuery,
    String? selectedYear,
    bool? fromCache,
    String? errorMessage,
  }) {
    return PublicationsState(
      status: status ?? this.status,
      allItems: allItems ?? this.allItems,
      items: items ?? this.items,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedYear: selectedYear ?? this.selectedYear,
      fromCache: fromCache ?? this.fromCache,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        allItems,
        items,
        searchQuery,
        selectedYear,
        fromCache,
        errorMessage,
      ];
}

class PublicationsCubit extends Cubit<PublicationsState> {
  PublicationsCubit(this._repository) : super(const PublicationsState());

  final PublicationsRepository _repository;

  Future<void> loadPublications({String? keyword}) async {
    final query = keyword ?? state.searchQuery;
    emit(state.copyWith(status: PublicationsStatus.loading, searchQuery: query));
    try {
      final res = await _repository.getPublications(keyword: query);
      final filtered = _filterByYear(res.data, state.selectedYear);
      emit(state.copyWith(
        status: PublicationsStatus.success,
        allItems: res.data,
        items: filtered,
        fromCache: res.fromCache,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: PublicationsStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: PublicationsStatus.failure,
        errorMessage: 'Gagal memuat katalog publikasi statistik.',
      ));
    }
  }

  void selectYear(String year) {
    emit(state.copyWith(
      selectedYear: year,
      items: _filterByYear(state.allItems, year),
    ));
  }

  List<PublicationItem> _filterByYear(
    List<PublicationItem> source,
    String year,
  ) {
    if (year == 'Semua' || year.isEmpty) {
      return source;
    }
    return source.where((item) => item.releaseYear == year).toList();
  }
}

enum PublicationDetailStatus { initial, loading, success, failure }

class PublicationDetailState extends Equatable {
  const PublicationDetailState({
    this.status = PublicationDetailStatus.initial,
    this.item,
    this.fromCache = false,
    this.errorMessage,
  });

  final PublicationDetailStatus status;
  final PublicationItem? item;
  final bool fromCache;
  final String? errorMessage;

  PublicationDetailState copyWith({
    PublicationDetailStatus? status,
    PublicationItem? item,
    bool? fromCache,
    String? errorMessage,
  }) {
    return PublicationDetailState(
      status: status ?? this.status,
      item: item ?? this.item,
      fromCache: fromCache ?? this.fromCache,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, item, fromCache, errorMessage];
}

class PublicationDetailCubit extends Cubit<PublicationDetailState> {
  PublicationDetailCubit(this._repository)
      : super(const PublicationDetailState());

  final PublicationsRepository _repository;

  Future<void> loadDetail(String id) async {
    emit(state.copyWith(status: PublicationDetailStatus.loading));
    try {
      final res = await _repository.getPublicationDetail(id);
      emit(state.copyWith(
        status: PublicationDetailStatus.success,
        item: res.data,
        fromCache: res.fromCache,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: PublicationDetailStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: PublicationDetailStatus.failure,
        errorMessage: 'Gagal memuat detail publikasi.',
      ));
    }
  }
}
