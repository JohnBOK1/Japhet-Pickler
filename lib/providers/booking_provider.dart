import 'package:flutter/material.dart';
import 'package:pickleball_app/models/booking.dart';
import 'package:pickleball_app/services/api_service.dart';
import 'package:pickleball_app/utils/constants.dart';
import 'dart:convert';

class BookingProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  List<Booking> _bookings = [];
  Booking? _currentBooking;
  bool _isLoading = false;
  String? _error;

  List<Booking> get bookings => _bookings;
  Booking? get currentBooking => _currentBooking;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchBookings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.get(AppConstants.bookings);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _bookings = data.map((json) => Booking.fromJson(json)).toList();
      } else {
        _error = 'Failed to load bookings';
      }
    } catch (e) {
      _error = 'Network error';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createBooking(Map<String, dynamic> bookingData) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.post(AppConstants.bookings, bookingData);
      
      if (response.statusCode == 201) {
        _currentBooking = Booking.fromJson(json.decode(response.body));
        await fetchBookings();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> cancelBooking(int bookingId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.patch(
        '${AppConstants.bookings}/$bookingId/cancel',
        {},
      );
      
      if (response.statusCode == 200) {
        await fetchBookings();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}