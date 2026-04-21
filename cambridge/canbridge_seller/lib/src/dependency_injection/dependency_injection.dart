import 'package:get_it/get_it.dart';

import '../data/repository_impl/api_repository_impl.dart';
import '../domain/services_impl/common_services_impl.dart';
import '../domain/services_impl/gig_services_impl.dart';
import '../domain/services_impl/location_services_impl.dart';
import '../domain/services_impl/user_services_impl.dart';
import '../presentation/controllers/common_controller.dart';
import '../presentation/controllers/gig_controller.dart';
import '../presentation/controllers/location_controller.dart';
import '../presentation/controllers/user_controller.dart';

final GetIt getIt = GetIt.instance;

void setupDependencyInjection() {
  getIt.registerLazySingleton<LocationServicesImpl>(
      () => LocationServicesImpl());

  getIt.registerFactory<LocationController>(() => LocationController(
        getIt<LocationServicesImpl>(),
      ));
  getIt.registerLazySingleton<CommonServicesImpl>(
      () => CommonServicesImpl(gigServices: getIt<GigServicesImpl>()));
  getIt.registerFactory<CommonController>(() => CommonController(
        commonServices: getIt<CommonServicesImpl>(),
      ));
  getIt.registerLazySingleton<ApiRepositoryImpl>(() => ApiRepositoryImpl());

  getIt.registerLazySingleton<UserServicesImpl>(() => UserServicesImpl(
      apiRepository: getIt<ApiRepositoryImpl>(),
      commonServices: getIt<CommonServicesImpl>()));
  getIt.registerFactory<UserController>(() => UserController(
        userServices: getIt<UserServicesImpl>(),
      ));

  getIt.registerLazySingleton<GigServicesImpl>(() => GigServicesImpl(
        apiRepository: getIt<ApiRepositoryImpl>(),
      ));

  getIt.registerFactory<GigController>(() => GigController(
        gigServices: getIt<GigServicesImpl>(),
      ));
}
