import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/calendar_service.dart';

enum HabitFrequency {
  daily,
  weekly,
  custom,
}

class HabitModel {
  final String? id;
  final String name;
  final HabitFrequency frequency;
  final List<int> customDays; // 0 = Sunday, 6 = Saturday
  final int streak;
  final DateTime createdAt;
  final String userId;
  final List<DateTime> completedDates;
  final List<Map<String, dynamic>> subtasks; //new
  final bool? hasReminder; //new
  final DateTime? startDate;
  final DateTime? endDate;
  final TimeOfDay? dueTime;
  final RecurranceRule? rrule;
  final bool isSuspended;


  HabitModel({
    this.id,
    required this.name,
    required this.frequency,
    this.customDays = const [],
    this.streak = 0,
    required this.createdAt,
    required this.userId,
    this.completedDates = const [],
    this.subtasks = const [], //new
    this.hasReminder,//new
    this.startDate,
    this.endDate,
    this.dueTime,
    this.rrule,
    this.isSuspended = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'frequency': frequency.name,
      'customDays': customDays,
      'streak': streak,
      'createdAt': Timestamp.fromDate(createdAt),
      'userId': userId,
      'completedDates': completedDates.map((date) => Timestamp.fromDate(date)).toList(),
      'subtasks': subtasks, //new
      'hasReminder': hasReminder ?? false, //new
      'startDate': startDate != null ? Timestamp.fromDate(startDate!) : null,
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      'dueHour': dueTime?.hour,
      'dueMinute': dueTime?.minute,
      'rrule': rrule?.toMap(),
      'isSuspended': isSuspended,

    };
  }

  factory HabitModel.fromMap(String id, Map<String, dynamic> map) {
    return HabitModel(
      id: id,
      name: map['name'] ?? '',
      frequency: HabitFrequency.values.firstWhere(
        (e) => e.name == map['frequency'],
        orElse: () => HabitFrequency.daily,
      ),
      customDays: List<int>.from(map['customDays'] ?? []),
      streak: map['streak'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      userId: map['userId'] ?? '',
      completedDates: (map['completedDates'] as List<dynamic>?)
              ?.map((e) => (e as Timestamp).toDate())
              .toList() ??
          [],
      subtasks: List<Map<String, dynamic>>.from(map['subtasks'] ?? []), //new
      hasReminder: map['hasReminder'] ?? false, //new
      startDate: (map['startDate'] as Timestamp?)?.toDate(),
      endDate: (map['endDate'] as Timestamp?)?.toDate(),
      dueTime: (map['dueHour'] != null && map['dueMinute'] != null)
          ? TimeOfDay(hour: map['dueHour'], minute: map['dueMinute'])
          : null,
      rrule: map['rrule'] != null
          ? RecurranceRule.fromMap(Map<String, dynamic>.from(map['rrule']))
          : null,
          isSuspended: map['isSuspended'] ?? false,
    );
  }

  HabitModel copyWith({
    String? id,
    String? name,
    HabitFrequency? frequency,
    List<int>? customDays,
    int? streak,
    DateTime? createdAt,
    String? userId,
    List<DateTime>? completedDates,
    List<Map<String, dynamic>>? subtasks, //new
    bool? hasReminder, //new
    DateTime? startDate,
    DateTime? endDate,
    TimeOfDay? dueTime,
    RecurranceRule? rrule,
    bool? isSuspended,

  }) {
    return HabitModel(
      id: id ?? this.id,
      name: name ?? this.name,
      frequency: frequency ?? this.frequency,
      customDays: customDays ?? this.customDays,
      streak: streak ?? this.streak,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
      completedDates: completedDates ?? this.completedDates,
      subtasks: subtasks ?? this.subtasks, //new
      hasReminder: hasReminder ?? this.hasReminder, //new
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      dueTime: dueTime ?? this.dueTime,
      rrule: rrule ?? this.rrule,
      isSuspended: isSuspended ?? this.isSuspended,

    );
  }
}

