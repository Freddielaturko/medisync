import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();

  // İnternet var mı?
  Future<bool> isConnected() async {
    final result = await _connectivity.checkConnectivity();
    return result.first != ConnectivityResult.none;
  }

  // İnternet durumunu dinle
  Stream<bool> get connectivityStream => _connectivity
      .onConnectivityChanged
      .map((result) => result.first != ConnectivityResult.none);
}