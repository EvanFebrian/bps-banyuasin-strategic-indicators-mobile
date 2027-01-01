import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/indicators/data/datasources/indicators_remote_datasource.dart';
import '../../features/indicators/data/repositories/indicators_repository_impl.dart';
import '../../features/indicators/domain/repositories/indicators_repository.dart';
import '../../features/indicators/presentation/cubit/indicators_cubit.dart';
import '../../features/indicators/presentation/cubit/table_detail_cubit.dart';
import '../../features/news/data/datasources/news_remote_datasource.dart';
import '../../features/news/data/repositories/news_repository_impl.dart';
import '../../features/news/domain/repositories/news_repository.dart';
import '../../features/news/presentation/cubit/news_cubit.dart';
import '../../features/publications/data/datasources/publications_remote_datasource.dart';
import '../../features/publications/data/repositories/publications_repository_impl.dart';
import '../../features/publications/domain/repositories/publications_repository.dart';
import '../../features/publications/presentation/cubit/publications_cubit.dart';
import '../../features/service_request/data/datasources/service_request_remote_datasource.dart';
import '../../features/service_request/domain/repositories/service_request_repository.dart';
import '../../features/service_request/presentation/cubit/service_request_cubit.dart';
import '../../features/survey/data/datasources/survey_remote_datasource.dart';
import '../../features/survey/domain/repositories/survey_repository.dart';
import '../../features/survey/presentation/cubit/survey_cubit.dart';
import '../network/api_client.dart';
import '../storage/local_cache_service.dart';
import '../theme/display_preference_cubit.dart';
import '../theme/theme_cubit.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  if (sl.isRegistered<ApiClient>()) {
    return;
  }

  final prefs = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerLazySingleton<LocalCacheService>(() => LocalCacheService(sl()));
  sl.registerLazySingleton<ThemeCubit>(() => ThemeCubit(cacheService: sl()));
  sl.registerLazySingleton<DisplayPreferenceCubit>(
    () => DisplayPreferenceCubit(cacheService: sl()),
  );
  sl.registerLazySingleton<ApiClient>(ApiClient.new);

  // Indicators
  sl.registerLazySingleton<IndicatorsRemoteDataSource>(
    () => IndicatorsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<IndicatorsRepository>(
    () => IndicatorsRepositoryImpl(
      remoteDataSource: sl(),
      cacheService: sl(),
    ),
  );
  sl.registerFactory<IndicatorsCubit>(() => IndicatorsCubit(sl()));
  sl.registerFactory<TableDetailCubit>(() => TableDetailCubit(sl()));

  // News
  sl.registerLazySingleton<NewsRemoteDataSource>(
    () => NewsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<NewsRepository>(
    () => NewsRepositoryImpl(
      remoteDataSource: sl(),
      cacheService: sl(),
    ),
  );
  sl.registerFactory<NewsCubit>(() => NewsCubit(sl()));
  sl.registerFactory<NewsDetailCubit>(() => NewsDetailCubit(sl()));

  // Publications
  sl.registerLazySingleton<PublicationsRemoteDataSource>(
    () => PublicationsRemoteDataSource(sl()),
  );
  sl.registerLazySingleton<PublicationsRepository>(
    () => PublicationsRepositoryImpl(
      remoteDataSource: sl(),
      cacheService: sl(),
    ),
  );
  sl.registerFactory<PublicationsCubit>(() => PublicationsCubit(sl()));
  sl.registerFactory<PublicationDetailCubit>(
    () => PublicationDetailCubit(sl()),
  );

  // Service Requests (Audiensi & Permohonan Data)
  sl.registerLazySingleton<ServiceRequestRepository>(
    () => ServiceRequestRemoteDataSource(sl()),
  );
  sl.registerFactory<ServiceRequestCubit>(
    () => ServiceRequestCubit(sl(), cacheService: sl()),
  );

  // Satisfaction Survey
  sl.registerLazySingleton<SurveyRepository>(
    () => SurveyRemoteDataSource(sl()),
  );
  sl.registerFactory<SurveyCubit>(() => SurveyCubit(sl()));
}
