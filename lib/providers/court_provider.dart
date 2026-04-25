import 'package:flutter/material.dart';
import 'package:pickleball_app/models/court.dart';
import 'package:pickleball_app/services/api_service.dart';
import 'package:pickleball_app/utils/constants.dart';
import 'dart:convert';

class CourtProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  List<Court> _courts = [];
  bool _isLoading = false;
  String? _error;

  List<Court> get courts => _courts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCourts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _api.get(AppConstants.courts);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _courts = data.map((json) => Court.fromJson(json)).toList();
      } else {
        _error = 'Failed to load courts';
      }
    } catch (e) {
      _error = 'Network error';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Court?> getCourtById(int id) async {
    try {
      final response = await _api.get('${AppConstants.courts}/$id');
      
      if (response.statusCode == 200) {
        return Court.fromJson(json.decode(response.body));
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> createCourt(Map<String, dynamic> courtData) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.post(AppConstants.courts, courtData);
      
      if (response.statusCode == 201) {
        await fetchCourts();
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

  Future<bool> updateCourt(int id, Map<String, dynamic> courtData) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.put('${AppConstants.courts}/$id', courtData);
      
      if (response.statusCode == 200) {
        await fetchCourts();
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