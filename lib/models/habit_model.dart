import 'package:cloud_firestore/cloud_firestore.dart';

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

  HabitModel({
    this.id,
    required this.name,
    required this.frequency,
    this.customDays = const [],
    this.streak = 0,
    required this.createdAt,
    required this.userId,
    this.completedDates = const [],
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
    );
  }
}

