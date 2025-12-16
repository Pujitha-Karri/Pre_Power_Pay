import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/household.dart';
import '../models/user.dart' as model;
import '../services/user_service.dart';
import '../services/household_service.dart';
import '../services/notification_service.dart';
import '../services/local_storage_service.dart';
import '../services/connectivity_service.dart';
import '../services/mock_data_service.dart';
import '../services/mock_auth_service.dart';

class AppProvider with ChangeNotifier {
  final UserService _userService = UserService();
  final HouseholdService _householdService = HouseholdService();
  final NotificationService _notificationService = NotificationService();
  final LocalStorageService _localStorageService = LocalStorageService();
  final ConnectivityService _connectivityService = ConnectivityService();
  final MockAuthService _mockAuthService = MockAuthService();

  model.User? _currentUser;
  Household? _currentHousehold;
  int _unreadNotificationsCount = 0;
  bool _isLoading = false;
  bool _isOnline = true;
  DateTime? _lastSyncTime;

  // Getters
  model.User? get currentUser => _currentUser;
  Household? get currentHousehold => _currentHousehold;
  int get unreadNotificationsCount => _unreadNotificationsCount;
  bool get isLoading => _isLoading;
  bool get isOnline => _isOnline;
  DateTime? get lastSyncTime => _lastSyncTime;

  AppProvider() {
    // Initialize local storage
    _localStorageService.init().then((_) {
      // Load cached data
      _loadCachedData();
    });
    
    // Listen for connectivity changes
    _connectivityService.onConnectivityChanged.listen((List<ConnectivityResult> connectivityResult) {
      _isOnline = !connectivityResult.contains(ConnectivityResult.none);
      notifyListeners();
      
      // If we're back online, sync offline data
      if (_isOnline) {
        _syncOfflineData();
      }
    });
  }

  // Load cached data from local storage
  Future<void> _loadCachedData() async {
    try {
      // Load user data from cache
      Map<String, dynamic>? cachedUser = _localStorageService.getUserData();
      if (cachedUser != null) {
        _currentUser = model.User.fromJson(cachedUser);
      }
      
      // Load household data from cache
      Map<String, dynamic>? cachedHousehold = _localStorageService.getHouseholdData();
      if (cachedHousehold != null) {
        _currentHousehold = Household.fromJson(cachedHousehold, cachedHousehold['id'] ?? '');
      }
      
      // Load last sync time
      _lastSyncTime = _localStorageService.getLastSyncTime();
      
      notifyListeners();
    } catch (e) {
      print('Error loading cached data: $e');
    }
  }

  // Load user data (online)
  Future<void> loadUserData() async {
    _setLoading(true);
    try {
      // Check connectivity
      bool hasInternet = await _connectivityService.hasInternetConnection();
      _isOnline = hasInternet;
      
      // For mock implementation, always load mock data
      if (_mockAuthService.isAuthenticated && _mockAuthService.currentUser != null) {
        // Load current user from mock service
        _currentUser = _mockAuthService.currentUser;
        
        // Load user's household from mock data
        _currentHousehold = MockDataService.getHouseholdByUserId(_currentUser!.uid);
        
        // Load notifications count from mock data
        final notifications = MockDataService.getNotificationsByUserId(_currentUser!.uid);
        _unreadNotificationsCount = notifications.where((n) => n['isRead'] == false).length;
        
        // Cache data locally
        if (_currentUser != null) {
          await _localStorageService.saveUserData(_currentUser!.toJson());
        }
        if (_currentHousehold != null) {
          await _localStorageService.saveHouseholdData(_currentHousehold!.toJson());
        }
        
        // Update last sync time
        _lastSyncTime = DateTime.now();
        await _localStorageService.saveLastSyncTime(_lastSyncTime!);
      } else {
        // Load from cache when offline
        await _loadCachedData();
      }
      
      notifyListeners();
    } catch (e) {
      print('Error loading user data: $e');
      // Try to load from cache as fallback
      await _loadCachedData();
    } finally {
      _setLoading(false);
    }
  }

  // Refresh user data
  Future<void> refreshUserData() async {
    await loadUserData();
  }

  // Update household balance
  Future<void> updateHouseholdBalance(double amount, double units) async {
    if (_currentHousehold != null) {
      try {
        // Check connectivity
        bool hasInternet = await _connectivityService.hasInternetConnection();
        
        if (hasInternet) {
          // Update in Firebase
          await _householdService.updateHouseholdBalance(_currentHousehold!.id, amount, units);
          
          // Update local copy
          _currentHousehold = Household(
            id: _currentHousehold!.id,
            userId: _currentHousehold!.userId,
            buildingId: _currentHousehold!.buildingId,
            flatNumber: _currentHousehold!.flatNumber,
            meterNumber: _currentHousehold!.meterNumber,
            caNumber: _currentHousehold!.caNumber,
            connectedLoadKW: _currentHousehold!.connectedLoadKW,
            tariffType: _currentHousehold!.tariffType,
            currentBalance: _currentHousehold!.currentBalance + amount,
            currentBalanceKWh: _currentHousehold!.currentBalanceKWh + units,
            lastReading: _currentHousehold!.lastReading,
            isActive: _currentHousehold!.isActive,
            createdAt: _currentHousehold!.createdAt,
            updatedAt: DateTime.now(),
          );
          
          // Cache updated data
          await _localStorageService.saveHouseholdData(_currentHousehold!.toJson());
        } else {
          // Store transaction locally for sync when online
          Map<String, dynamic> offlineTransaction = {
            'type': 'balance_update',
            'householdId': _currentHousehold!.id,
            'amount': amount,
            'units': units,
            'timestamp': DateTime.now().millisecondsSinceEpoch,
          };
          
          await _localStorageService.addOfflineTransaction(offlineTransaction);
          
          // Update local copy immediately
          _currentHousehold = Household(
            id: _currentHousehold!.id,
            userId: _currentHousehold!.userId,
            buildingId: _currentHousehold!.buildingId,
            flatNumber: _currentHousehold!.flatNumber,
            meterNumber: _currentHousehold!.meterNumber,
            caNumber: _currentHousehold!.caNumber,
            connectedLoadKW: _currentHousehold!.connectedLoadKW,
            tariffType: _currentHousehold!.tariffType,
            currentBalance: _currentHousehold!.currentBalance + amount,
            currentBalanceKWh: _currentHousehold!.currentBalanceKWh + units,
            lastReading: _currentHousehold!.lastReading,
            isActive: _currentHousehold!.isActive,
            createdAt: _currentHousehold!.createdAt,
            updatedAt: DateTime.now(),
          );
        }
        
        notifyListeners();
      } catch (e) {
        print('Error updating household balance: $e');
        rethrow;
      }
    }
  }

  // Sync offline data when back online
  Future<void> _syncOfflineData() async {
    try {
      List<Map<String, dynamic>> offlineTransactions = _localStorageService.getOfflineTransactions();
      
      if (offlineTransactions.isNotEmpty) {
        for (Map<String, dynamic> transaction in offlineTransactions) {
          String type = transaction['type'];
          
          if (type == 'balance_update') {
            String householdId = transaction['householdId'];
            double amount = transaction['amount'].toDouble();
            double units = transaction['units'].toDouble();
            
            // Apply the transaction
            await _householdService.updateHouseholdBalance(householdId, amount, units);
          }
          // Add more transaction types as needed
        }
        
        // Clear offline transactions after sync
        await _localStorageService.saveOfflineTransactions([]);
      }
    } catch (e) {
      print('Error syncing offline data: $e');
    }
  }

  // Update notifications count
  Future<void> updateNotificationsCount() async {
    try {
      bool hasInternet = await _connectivityService.hasInternetConnection();
      
      if (hasInternet) {
        _unreadNotificationsCount = await _notificationService.getUnreadNotificationsCount();
        notifyListeners();
      }
      // When offline, keep the cached count
    } catch (e) {
      print('Error updating notifications count: $e');
    }
  }

  // Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      bool hasInternet = await _connectivityService.hasInternetConnection();
      
      if (hasInternet) {
        await _notificationService.markNotificationAsRead(notificationId);
        if (_unreadNotificationsCount > 0) {
          _unreadNotificationsCount--;
          notifyListeners();
        }
      } else {
        // Store locally to sync later
        Map<String, dynamic> offlineTransaction = {
          'type': 'mark_notification_read',
          'notificationId': notificationId,
          'timestamp': DateTime.now().millisecondsSinceEpoch,
        };
        
        await _localStorageService.addOfflineTransaction(offlineTransaction);
      }
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _mockAuthService.signOut();
      await FirebaseAuth.instance.signOut();
      _currentUser = null;
      _currentHousehold = null;
      _unreadNotificationsCount = 0;
      
      // Clear local storage
      await _localStorageService.clearAllData();
      
      notifyListeners();
    } catch (e) {
      print('Error during logout: $e');
    }
  }

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Dispose resources
  void dispose() {
    _connectivityService.dispose();
    super.dispose();
  }
}