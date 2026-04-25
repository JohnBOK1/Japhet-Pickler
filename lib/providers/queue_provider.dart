import 'package:flutter/material.dart';
import 'package:pickleball_app/models/queue.dart';
import 'package:pickleball_app/services/api_service.dart';
import 'package:pickleball_app/utils/constants.dart';
import 'dart:convert';

class QueueProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  List<QueueEntry> _queueEntries = [];
  bool _isLoading = false;
  String? _error;

  List<QueueEntry> get queueEntries => _queueEntries;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchQueueEntries({int? courtId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      String endpoint = AppConstants.queue;
      if (courtId != null) {
        endpoint = '$endpoint?court_id=$courtId';
      }
      
      final response = await _api.get(endpoint);
      
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _queueEntries = data.map((json) => QueueEntry.fromJson(json)).toList();
      } else {
        _error = 'Failed to load queue';
      }
    } catch (e) {
      _error = 'Network error';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> joinQueue({
    required int courtId,
    required int partySize,
    String? preferredStartTime,
    required int preferredDuration,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.post(AppConstants.queue, {
        'court_id': courtId,
        'party_size': partySize,
        'preferred_start_time': preferredStartTime,
        'preferred_duration': preferredDuration,
      });
      
      if (response.statusCode == 201) {
        await fetchQueueEntries(courtId: courtId);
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

  Future<bool> cancelQueue(int queueId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _api.delete('${AppConstants.queue}/$queueId');
      
      if (response.statusCode == 200) {
        await fetchQueueEntries();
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