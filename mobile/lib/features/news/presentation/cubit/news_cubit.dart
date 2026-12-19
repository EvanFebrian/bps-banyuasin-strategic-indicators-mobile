import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';
import '../../domain/entities/news_item.dart';
import '../../domain/repositories/news_repository.dart';

enum NewsStatus { initial, loading, success, failure }

class NewsState extends Equatable {
  const NewsState({
    this.status = NewsStatus.initial,
    this.items = const [],
    this.searchQuery = '',
    this.fromCache = false,
    this.errorMessage,
  });

  final NewsStatus status;
  final List<NewsItem> items;
  final String searchQuery;
  final bool fromCache;
  final String? errorMessage;

  NewsState copyWith({
    NewsStatus? status,
    List<NewsItem>? items,
    String? searchQuery,
    bool? fromCache,
    String? errorMessage,
  }) {
    return NewsState(
      status: status ?? this.status,
      items: items ?? this.items,
      searchQuery: searchQuery ?? this.searchQuery,
      fromCache: fromCache ?? this.fromCache,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, items, searchQuery, fromCache, errorMessage];
}

class NewsCubit extends Cubit<NewsState> {
  NewsCubit(this._repository) : super(const NewsState());

  final NewsRepository _repository;

  Future<void> loadNews({String? keyword}) async {
    final query = keyword ?? state.searchQuery;
    emit(state.copyWith(status: NewsStatus.loading, searchQuery: query));
    try {
      final res = await _repository.getNews(keyword: query);
      emit(state.copyWith(
        status: NewsStatus.success,
        items: res.data,
        fromCache: res.fromCache,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: NewsStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: NewsStatus.failure,
        errorMessage: 'Gagal memuat daftar berita.',
      ));
    }
  }
}

enum NewsDetailStatus { initial, loading, success, failure }

class NewsDetailState extends Equatable {
  const NewsDetailState({
    this.status = NewsDetailStatus.initial,
    this.item,
    this.fromCache = false,
    this.errorMessage,
  });

  final NewsDetailStatus status;
  final NewsItem? item;
  final bool fromCache;
  final String? errorMessage;

  NewsDetailState copyWith({
    NewsDetailStatus? status,
    NewsItem? item,
    bool? fromCache,
    String? errorMessage,
  }) {
    return NewsDetailState(
      status: status ?? this.status,
      item: item ?? this.item,
      fromCache: fromCache ?? this.fromCache,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, item, fromCache, errorMessage];
}

class NewsDetailCubit extends Cubit<NewsDetailState> {
  NewsDetailCubit(this._repository) : super(const NewsDetailState());

  final NewsRepository _repository;

  Future<void> loadDetail(String id) async {
    emit(state.copyWith(status: NewsDetailStatus.loading));
    try {
      final res = await _repository.getNewsDetail(id);
      emit(state.copyWith(
        status: NewsDetailStatus.success,
        item: res.data,
        fromCache: res.fromCache,
      ));
    } on ApiException catch (e) {
      emit(state.copyWith(
        status: NewsDetailStatus.failure,
        errorMessage: e.message,
      ));
    } catch (_) {
      emit(state.copyWith(
        status: NewsDetailStatus.failure,
        errorMessage: 'Gagal memuat detail berita.',
      ));
    }
  }
}
