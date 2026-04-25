import 'package:flutter/material.dart';

class QueueEntry {
  final int id;
  final int courtId;
  final int userId;
  final int queuePosition;
  final int partySize;
  final String? preferredStartTime;
  final int preferredDuration;
  final String status;

  QueueEntry({
    required this.id,
    required this.courtId,
    required this.userId,
    required this.queuePosition,
    required this.partySize,
    this.preferredStartTime,
    required this.preferredDuration,
    required this.status,
  });

  factory QueueEntry.fromJson(Map<String, dynamic> json) {
    return QueueEntry(
      id: json['id'],
      courtId: json['court_id'],
      userId: json['user_id'],
      queuePosition: json['queue_position'],
      partySize: json['party_size'],
      preferredStartTime: json['preferred_start_time'],
      preferredDuration: json['preferred_duration'],
      status: json['status'],
    );
  }

  Color get statusColor {
    switch (status) {
      case 'waiting':
        return const Color(0xFFFFC107);
      case 'notified':
        return const Color(0xFF2196F3);
      case 'confirmed':
        return const Color(0xFF4CAF50);
      case 'playing':
        return const Color(0xFF9C27B0);
      case 'completed':
        return const Color(0xFF4CAF50);
      case 'cancelled':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}