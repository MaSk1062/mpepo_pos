import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService;
  final StorageService _storageService;

  User? _user;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._apiService, this._storageService);

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<void> initializeAuth() async {
    _isLoading = true;
    // Don't notify listeners during initialization to avoid build conflicts
    // notifyListeners();

    try {
      final token = await _storageService.getAuthToken();
      if (token != null) {
        _apiService.setAuthToken(token);
        await _loadUserProfile();
      }
    } catch (e) {
      _error = e.toString();
      await _clearAuth();
    } finally {
      _isLoading = false;
      // Use post frame callback to avoid build conflicts
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    }
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.login(username, password);
      
      if (response['access_token'] != null) {
        final token = response['access_token'];
        await _storageService.saveAuthToken(token);
        _apiService.setAuthToken(token);

        if (response['user'] != null) {
          _user = User.fromJson(response['user']);
          await _storageService.saveUserData(response['user']);
        }

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = 'Login failed: No access token received';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.logout();
    } catch (e) {
      // Continue with logout even if API call fails
      print('Logout API call failed: $e');
    } finally {
      await _clearAuth();
    }
  }

  Future<void> _loadUserProfile() async {
    try {
      final response = await _apiService.getProfile();
      if (response['user'] != null) {
        _user = User.fromJson(response['user']);
        await _storageService.saveUserData(response['user']);
      }
    } catch (e) {
      _error = e.toString();
      await _clearAuth();
    }
  }

  Future<void> _clearAuth() async {
    _user = null;
    _error = null;
    _isLoading = false;
    
    await _storageService.clearAuthToken();
    await _storageService.clearUserData();
    _apiService.clearAuthToken();
    
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> refreshUser() async {
    if (_user != null) {
      await _loadUserProfile();
    }
  }
}
