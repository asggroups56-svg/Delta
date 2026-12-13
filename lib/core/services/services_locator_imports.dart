part of 'services_locator.dart';

final sl = GetIt.instance;
Future<void> initDependencies() async {
  sl.registerLazySingleton<InternetConnection>(() => InternetConnection());
  sl.registerLazySingleton<CacheHelper>(() => CacheHelper());
  sl.registerLazySingleton<SessionManager>(() => SessionManager());
  sl.registerLazySingleton<Dio>(() => Dio());
  sl.registerLazySingleton<AppInterceptors>(
    () => AppInterceptors(dio: sl(), sessionManager: sl()),
  );
  sl.registerFactory<ApiConsumer>(() => DioConsumer(client: sl()));
  sl.registerLazySingleton<AuthRepo>(() => AuthRepoImpl(sl(), sl(), sl()));
  sl.registerLazySingleton<CompanyRepo>(() => CompanyRepoImpl(sl()));
  sl.registerLazySingleton<HomeRepo>(() => HomeRepo(sl()));
  sl.registerLazySingleton<ReportsRepo>(() => ReportsRepoImpl(sl()));
  sl.registerLazySingleton<LookupRepo>(() => LookupRepoImpl(sl()));
  sl.registerFactory<AuthCubit>(() => AuthCubit(sl()));
  sl.registerFactory<CompanyCubit>(() => CompanyCubit(sl()));
  sl.registerFactory<ReportsCubit>(() => ReportsCubit(sl()));
}
