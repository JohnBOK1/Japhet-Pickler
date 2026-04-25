import 'package:flutter/material.dart';
import 'package:pickleball_app/models/user.dart';
import 'package:pickleball_app/services/auth_service.dart';
import 'package:pickleball_app/services/storage_service.dart';
import 'dart:convert';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _user;
  bool _isLoading = false;

  // Built-in credentials for testing/demo
  final String _defaultEmail = 'admin@demo.com';
  final String _defaultPassword = 'password123';

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _loadUser();
  }

  void _loadUser() {
    final userData = StorageService.getUser();
    if (userData != null) {
      _user = User.fromJson(userData);
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    // Check built-in credentials before using AuthService
    if (email == _defaultEmail && password == _defaultPassword) {
      _user = User(
        id: 0,
        name: 'Admin User',
        email: _defaultEmail,
        phone: '555-0100',
        role: 'admin',
        avatar: null,
      );
      
      // Save user data to storage
      await StorageService.setUser(_user!.toJson());
      await StorageService.setToken('demo_token_12345');
      
      _isLoading = false;
      notifyListeners();
      return true;
    }

    final result = await _authService.login(email, password);

    if (result['success']) {
      _user = User.fromJson(result['data']['user']);
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(Map<String, dynamic> userData) async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.register(userData);

    if (result['success']) {
      _user = User.fromJson(result['data']['user']);
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update user information
  Future<bool> updateUser(User updatedUser) async {
    _isLoading = true;
    notifyListeners();

    try {
      // For demo admin user
      if (_user?.email == _defaultEmail) {
        _user = updatedUser;
        await StorageService.setUser(_user!.toJson());
        _isLoading = false;
        notifyListeners();
        return true;
      }

      // For real API users - call update endpoint
      final result = await _authService.updateUser(updatedUser.toJson());
      
      if (result['success']) {
        _user = updatedUser;
        await StorageService.setUser(_user!.toJson());
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update phone number specifically
  Future<bool> updatePhoneNumber(String newPhone) async {
    if (_user == null) return false;
    
    final updatedUser = _user!.copyWith(phone: newPhone);
    return updateUser(updatedUser);
  }

  // Update email specifically
  Future<bool> updateEmail(String newEmail) async {
    if (_user == null) return false;
    
    final updatedUser = _user!.copyWith(email: newEmail);
    return updateUser(updatedUser);
  }

  // Update name specifically
  Future<bool> updateName(String newName) async {
    if (_user == null) return false;
    
    final updatedUser = _user!.copyWith(name: newName);
    return updateUser(updatedUser);
  }

  // Update avatar
  Future<bool> updateAvatar(String? newAvatar) async {
    if (_user == null) return false;
    
    final updatedUser = _user!.copyWith(avatar: newAvatar);
    return updateUser(updatedUser);
  }

  // Change password
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    _isLoading = true;
    notifyListeners();

    try {
      // For demo admin user
      if (_user?.email == _defaultEmail) {
        _isLoading = false;
        notifyListeners();
        return true;
      }

      // For real API users
      final result = await _authService.changePassword(currentPassword, newPassword);
      
      _isLoading = false;
      notifyListeners();
      return result['success'];
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> logout() async {
    _isLoading = true;
    notifyListeners();

    final result = await _authService.logout();

    if (result['success'] || _user?.email == _defaultEmail) {
      // Allow logout even for built-in login
      _user = null;
      await StorageService.clearAll();
      _isLoading = false;
      notifyListeners();
      return true;
    } else {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}