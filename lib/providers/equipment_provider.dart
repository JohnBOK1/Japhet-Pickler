import 'package:flutter/material.dart';
import 'package:pickleball_app/models/equipment.dart';
import 'package:pickleball_app/services/api_service.dart';
import 'package:pickleball_app/utils/constants.dart';
import 'dart:convert';

class EquipmentProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  List<Equipment> _equipment = [];
  bool _isLoading = false;
  String? _error;

  List<Equipment> get equipment => _equipment;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchEquipment() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.get(AppConstants.equipment);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _equipment = data.map((json) => Equipment.fromJson(json)).toList();
      } else {
        _error = 'Failed to load equipment';
      }
    } catch (e) {
      _error = 'Network error';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> rentEquipment(Map<String, dynamic> rentalData) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.post('${AppConstants.equipment}/rent', rentalData);
      
      if (response.statusCode == 201) {
        await fetchEquipment();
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