import 'package:flutter/material.dart';
import 'package:pickleball_app/models/payment.dart';
import 'package:pickleball_app/services/api_service.dart';
import 'package:pickleball_app/utils/constants.dart';
import 'dart:convert';

class PaymentProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  List<Payment> _payments = [];
  bool _isLoading = false;
  String? _error;

  List<Payment> get payments => _payments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchPayments() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.get(AppConstants.payments);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _payments = data.map((json) => Payment.fromJson(json)).toList();
      } else {
        _error = 'Failed to load payments';
      }
    } catch (e) {
      _error = 'Network error';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> processPayment({
    required double amount,
    required String paymentMethod,
    int? bookingId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.post(AppConstants.payments, {
        'amount': amount,
        'payment_method': paymentMethod,
        'booking_id': bookingId,
      });
      
      if (response.statusCode == 201) {
        await fetchPayments();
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