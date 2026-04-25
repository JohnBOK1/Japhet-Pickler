import 'package:flutter/material.dart';

class AppConstants {
  static const String baseUrl = 'https://your-api.com/api';
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';

  // API Endpoints
  static const String login = '/login';
  static const String register = '/register';
  static const String logout = '/logout';
  static const String courts = '/courts';
  static const String bookings = '/bookings';
  static const String queue = '/queue';
  static const String equipment = '/equipment';
  static const String payments = '/payments';
  static const String profile = '/profile';

  // Status Colors
  static const Color availableColor = Color(0xFF4CAF50);
  static const Color occupiedColor = Color(0xFFF44336);
  static const Color maintenanceColor = Color(0xFFFF9800);
  static const Color waitingColor = Color(0xFFFFC107);
  static const Color confirmedColor = Color(0xFF4CAF50);
  static const Color cancelledColor = Color(0xFF9E9E9E);
}