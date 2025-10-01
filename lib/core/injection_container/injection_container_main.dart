part of 'injection_container.dart';


final sl = GetIt.instance;

Future<void> init() async {
  // Core Services
  sl.registerLazySingleton<http.Client>(() => http.Client());
  sl.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());

  sl.registerLazySingleton<HttpService>(() => HttpService(client: sl()));
  sl.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(storage: sl()),
  );

  // Features will be registered here
  // Auth feature dependencies
  // Patient List feature dependencies
  // Patient Registration feature dependencies
}
