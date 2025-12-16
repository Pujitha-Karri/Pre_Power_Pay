import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  StreamController<List<ConnectivityResult>> _connectivityController = StreamController<List<ConnectivityResult>>.broadcast();

  ConnectivityService() {
    _connectivity.onConnectivityChanged.listen(_onConnectivityChanged);
  }

  Stream<List<ConnectivityResult>> get onConnectivityChanged => _connectivityController.stream;

  Future<List<ConnectivityResult>> checkConnectivity() async {
    return await _connectivity.checkConnectivity();
  }

  bool get hasConnection {
    return _connectivityController.hasListener;
  }

  void _onConnectivityChanged(List<ConnectivityResult> result) {
    _connectivityController.add(result);
  }

  void dispose() {
    _connectivityController.close();
  }

  // Check if device is connected to WiFi
  Future<bool> isConnectedToWiFi() async {
    var connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult.contains(ConnectivityResult.wifi);
  }

  // Check if device is connected to mobile network
  Future<bool> isConnectedToMobileNetwork() async {
    var connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult.contains(ConnectivityResult.mobile);
  }

  // Check if device has internet connection
  Future<bool> hasInternetConnection() async {
    var connectivityResult = await _connectivity.checkConnectivity();
    return !connectivityResult.contains(ConnectivityResult.none);
  }
}