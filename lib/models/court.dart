import 'package:flutter/material.dart';

class Court {
  final int id;
  final String name;
  final String code;
  final String description;
  final String surfaceType;
  final double hourlyRate;
  final int maxPlayers;
  final String openTime;
  final String closeTime;
  final List<String> amenities;
  final String? image;
  final String status;
  final bool isActive;

  Court({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.surfaceType,
    required this.hourlyRate,
    required this.maxPlayers,
    required this.openTime,
    required this.closeTime,
    required this.amenities,
    this.image,
    required this.status,
    required this.isActive,
  });

  factory Court.fromJson(Map<String, dynamic> json) {
    return Court(
      id: json['id'],
      name: json['name'],
      code: json['code'],
      description: json['description'] ?? '',
      surfaceType: json['surface_type'],
      hourlyRate: (json['hourly_rate'] as num).toDouble(),
      maxPlayers: json['max_players'],
      openTime: json['open_time'],
      closeTime: json['close_time'],
      amenities: List<String>.from(json['amenities'] ?? []),
      image: json['image'],
      status: json['status'],
      isActive: json['is_active'] ?? true,
    );
  }

  Color get statusColor {
    switch (status) {
      case 'available':
        return const Color(0xFF4CAF50);
      case 'occupied':
        return const Color(0xFFF44336);
      case 'maintenance':
        return const Color(0xFFFF9800);
      default:
        return Colors.grey;
    }
  }

  String get statusText {
    switch (status) {
      case 'available':
        return 'Available';
      case 'occupied':
        return 'Occupied';
      case 'maintenance':
        return 'Under Maintenance';
      default:
        return status;
    }
  }
}