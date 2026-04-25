import 'package:flutter/material.dart';

class Booking {
  final int id;
  final String bookingNumber;
  final int userId;
  final int courtId;
  final String bookingDate;
  final String startTime;
  final String endTime;
  final int playerCount;
  final double courtFee;
  final double equipmentFee;
  final double totalAmount;
  final String status;
  final String paymentStatus;
  final String? notes;

  Booking({
    required this.id,
    required this.bookingNumber,
    required this.userId,
    required this.courtId,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.playerCount,
    required this.courtFee,
    required this.equipmentFee,
    required this.totalAmount,
    required this.status,
    required this.paymentStatus,
    this.notes,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      bookingNumber: json['booking_number'],
      userId: json['user_id'],
      courtId: json['court_id'],
      bookingDate: json['booking_date'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      playerCount: json['player_count'],
      courtFee: (json['court_fee'] as num).toDouble(),
      equipmentFee: (json['equipment_fee'] as num).toDouble(),
      totalAmount: (json['total_amount'] as num).toDouble(),
      status: json['status'],
      paymentStatus: json['payment_status'],
      notes: json['notes'],
    );
  }

  Color get statusColor {
    switch (status) {
      case 'pending':
        return const Color(0xFFFFC107);
      case 'confirmed':
        return const Color(0xFF4CAF50);
      case 'cancelled':
        return Colors.grey;
      case 'completed':
        return const Color(0xFF2196F3);
      default:
        return Colors.grey;
    }
  }

  Color get paymentStatusColor {
    switch (paymentStatus) {
      case 'paid':
        return const Color(0xFF4CAF50);
      case 'pending':
        return const Color(0xFFFFC107);
      case 'failed':
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
    }
  }
}