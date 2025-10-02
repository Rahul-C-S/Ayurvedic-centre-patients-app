part of 'injection_container.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core Services
  sl.registerFactory<http.Client>(() => http.Client());
  sl.registerFactory<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  sl.registerLazySingleton<HttpService>(() => HttpService(client: sl()));
  sl.registerFactory<SecureStorageService>(
    () => SecureStorageService(storage: sl()),
  );

  // Cubit (Global State)
  sl.registerLazySingleton(() => AuthCubit());

  // Features will be registered here
  await _initAuth();
  await _initPatientList();
  await _initPatientRegistration();
}

Future<void> _initAuth() async {
  // Data Sources
  sl.registerFactory<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(httpService: sl()),
  );
  sl.registerFactory<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(
      storageService: sl(),
      httpService: sl(),
    ),
  );

  // Repository
  sl.registerFactory<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()),
  );

  // Use Cases
  sl.registerFactory(() => Login(sl()));
  sl.registerFactory(() => GetLocalUser(sl()));
  sl.registerFactory(() => Logout(sl()));

  // BLoC
  sl.registerLazySingleton(
    () => AuthBloc(
      login: sl(),
      getLocalUser: sl(),
      logout: sl(),
      authCubit: sl(),
    ),
  );
}

Future<void> _initPatientList() async {
  // Data Sources
  sl.registerFactory<PatientRemoteDataSource>(
    () => PatientRemoteDataSourceImpl(httpService: sl()),
  );

  // Repository
  sl.registerFactory<PatientRepository>(
    () => PatientRepositoryImpl(remoteDataSource: sl()),
  );

  // Use Cases
  sl.registerFactory(() => FetchPatients(sl()));

  // BLoC
  sl.registerLazySingleton(
    () => PatientListBloc(fetchPatients: sl()),
  );
}

Future<void> _initPatientRegistration() async {
  // Data Sources
  sl.registerFactory<PatientRegistrationRemoteDataSource>(
    () => PatientRegistrationRemoteDataSourceImpl(httpService: sl()),
  );

  // Repository
  sl.registerFactory<PatientRegistrationRepository>(
    () => PatientRegistrationRepositoryImpl(remoteDataSource: sl()),
  );

  // Use Cases
  sl.registerFactory(() => GetTreatments(sl()));
  sl.registerFactory(() => GetBranches(sl()));
  sl.registerFactory(() => RegisterPatient(sl()));

  // BLoC
  sl.registerLazySingleton(
    () => PatientRegistrationBloc(
      getTreatments: sl(),
      getBranches: sl(),
      registerPatient: sl(),
    ),
  );
}
