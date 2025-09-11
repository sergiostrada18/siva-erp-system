import 'package:injectable/injectable.dart';

import '../network/network_client.dart';
import '../storage/local_storage.dart';

/// Module for registering core dependencies
@module
abstract class CoreModule {
  /// Register LocalStorage as singleton
  @preResolve
  @singleton
  Future<LocalStorage> get localStorage => LocalStorage.init();

  /// Register NetworkClient as singleton
  @singleton
  NetworkClient networkClient(LocalStorage localStorage) => NetworkClient(localStorage);
}