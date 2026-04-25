import 'dart:convert';
import 'package:pickleball_app/services/api_service.dart';
import 'package:pickleball_app/utils/constants.dart';
import 'package:pickleball_app/services/storage_service.dart';

class AuthService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _api.post(AppConstants.login, {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        await StorageService.setToken(data['token']);
        await StorageService.setUser(data['user']);
        return {'success': true, 'data': data};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'message': error['message'] ?? 'Login failed'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final response = await _api.post(AppConstants.register, userData);

      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        await StorageService.setToken(data['token']);
        await StorageService.setUser(data['user']);
        return {'success': true, 'data': data};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'message': error['message'] ?? 'Registration failed'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      final response = await _api.post(AppConstants.logout, {});

      if (response.statusCode == 200) {
        await StorageService.clearAll();
        return {'success': true};
      } else {
        return {'success': false, 'message': 'Logout failed'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await _api.post('/forgot-password', {'email': email});

      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        final error = json.decode(response.body);
        return {'success': false, 'message': error['message'] ?? 'Failed to send reset link'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error'};
    }
  }

  Future<Map<String, dynamic>> updateUser(Map<String, dynamic> userData) async {
  try {
    final response = await _api.put('/user/profile', userData);
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return {'success': true, 'user': data['user']};
    } else {
      final error = json.decode(response.body);
      return {'success': false, 'message': error['message'] ?? 'Update failed'};
    }
  } catch (e) {
    return {'success': false, 'message': 'Network error'};
  }
}

Future<Map<String, dynamic>> changePassword(String currentPassword, String newPassword) async {
  try {
    final response = await _api.post('/change-password', {
      'current_password': currentPassword,
      'new_password': newPassword,
      'new_password_confirmation': newPassword,
    });
    
    if (response.statusCode == 200) {
      return {'success': true};
    } else {
      final error = json.decode(response.body);
      return {'success': false, 'message': error['message'] ?? 'Password change failed'};
    }
  } catch (e) {
    return {'success': false, 'message': 'Network error'};
  }
}
}