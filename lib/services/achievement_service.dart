import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/achievement_model.dart';
import '../models/habit_model.dart';
import 'auth_service.dart';
import 'habit_service.dart';

class AchievementService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();
  final HabitService _habitService = HabitService();

  String get _userId => _authService.currentUserId ?? '';

  // Define all achievements
  final List<Achievement> _achievements = [
    Achievement(id: 'habit_create_1', title: 'Getting Started', description: 'Create your first habit.', icon: Icons.add_task),
    Achievement(id: 'habit_complete_1', title: 'First Step', description: 'Complete a habit for the first time.', icon: Icons.check_circle_outline),
    Achievement(id: 'streak_5', title: 'On a Roll', description: 'Maintain a 5-day streak on any habit.', icon: Icons.local_fire_department),
    Achievement(id: 'streak_10', title: 'Hot Streak', description: 'Maintain a 10-day streak on any habit.', icon: Icons.whatshot),
    Achievement(id: 'streak_30', title: 'Dedicated', description: 'Maintain a 30-day streak on any habit.', icon: Icons.military_tech),
    Achievement(id: 'streak_100', title: 'Habit Legend', description: 'Maintain a 100-day streak on any habit.', icon: Icons.emoji_events),
    Achievement(id: 'habit_5', title: 'Getting Serious', description: 'Track 5 different habits.', icon: Icons.playlist_add_check),
    Achievement(id: 'habit_10', title: 'Habit Collector', description: 'Track 10 different habits.', icon: Icons.inventory_2),
    Achievement(id: 'habit_20', title: 'Habit Guru', description: 'Track 20 different habits.', icon: Icons.school),
    Achievement(id: 'completions_50', title: 'Power User', description: 'Complete habits 50 times in total.', icon: Icons.trending_up),
    Achievement(id: 'completions_250', title: 'Super User', description: 'Complete habits 250 times in total.', icon: Icons.star),
    Achievement(id: 'perfect_day', title: 'Perfect Day', description: 'Complete all of your habits for today.', icon: Icons.calendar_today),
    Achievement(id: 'frequency_variety', title: 'Well-Rounded', description: 'Have at least one daily, one weekly, and one custom habit.', icon: Icons.explore),
    Achievement(id: 'weekend_warrior', title: 'Weekend Warrior', description: 'Complete a habit on a Saturday and a Sunday.', icon: Icons.sports_esports),
  ];

  // Get all achievements with their unlocked status
  Stream<List<Achievement>> getAchievements() {
    return _habitService.getHabits().asyncMap((habits) async {
      final unlockedIds = await _getUnlockedAchievementIds();
      for (var achievement in _achievements) {
        achievement.isUnlocked = unlockedIds.contains(achievement.id);
      }
      return _achievements;
    });
  }

  // Check and update achievements based on habit data
  Future<void> checkAndUnlockAchievements(List<HabitModel> habits) async {
    final unlockedIds = await _getUnlockedAchievementIds();
    List<String> newlyUnlocked = [];

    // Check for first habit created
    if (habits.isNotEmpty && !unlockedIds.contains('habit_create_1')) {
      newlyUnlocked.add('habit_create_1');
    }

    // Check for first habit completed
    if (habits.any((h) => h.completedDates.isNotEmpty) && !unlockedIds.contains('habit_complete_1')) {
      newlyUnlocked.add('habit_complete_1');
    }

    // Check for 5 habits
    if (habits.length >= 5 && !unlockedIds.contains('habit_5')) {
      newlyUnlocked.add('habit_5');
    }

    // Check for 10 habits
    if (habits.length >= 10 && !unlockedIds.contains('habit_10')) {
      newlyUnlocked.add('habit_10');
    }

    // Check for 20 habits
    if (habits.length >= 20 && !unlockedIds.contains('habit_20')) {
      newlyUnlocked.add('habit_20');
    }

    // Check for total completions
    int totalCompletions = habits.fold(0, (sum, habit) => sum + habit.completedDates.length);
    if (totalCompletions >= 50 && !unlockedIds.contains('completions_50')) {
      newlyUnlocked.add('completions_50');
    }
    if (totalCompletions >= 250 && !unlockedIds.contains('completions_250')) {
      newlyUnlocked.add('completions_250');
    }

    // Check for streaks
    for (var habit in habits) {
      if (habit.streak >= 5 && !unlockedIds.contains('streak_5')) {
        newlyUnlocked.add('streak_5');
      }
      if (habit.streak >= 10 && !unlockedIds.contains('streak_10')) {
        newlyUnlocked.add('streak_10');
      }
      if (habit.streak >= 30 && !unlockedIds.contains('streak_30')) {
        newlyUnlocked.add('streak_30');
      }
      if (habit.streak >= 100 && !unlockedIds.contains('streak_100')) {
        newlyUnlocked.add('streak_100');
      }
    }

    // Check for perfect day
    final today = DateTime.now();
    final todaysHabits = habits.where((habit) {
      // Logic to determine if a habit is for today
      // This should match the logic in home_screen.dart
      // Simplified for brevity
      return true; 
    }).toList();

    if (todaysHabits.isNotEmpty && todaysHabits.every((h) => h.completedDates.any((d) => d.year == today.year && d.month == today.month && d.day == today.day))) {
      if (!unlockedIds.contains('perfect_day')) {
        newlyUnlocked.add('perfect_day');
      }
    }

    // Check for frequency variety
    final frequencies = habits.map((h) => h.frequency).toSet();
    if (frequencies.contains(HabitFrequency.daily) && frequencies.contains(HabitFrequency.weekly) && frequencies.contains(HabitFrequency.custom)) {
      if (!unlockedIds.contains('frequency_variety')) {
        newlyUnlocked.add('frequency_variety');
      }
    }

    // Check for weekend warrior
    bool completedOnSaturday = habits.any((h) => h.completedDates.any((d) => d.weekday == DateTime.saturday));
    bool completedOnSunday = habits.any((h) => h.completedDates.any((d) => d.weekday == DateTime.sunday));
    if (completedOnSaturday && completedOnSunday) {
      if (!unlockedIds.contains('weekend_warrior')) {
        newlyUnlocked.add('weekend_warrior');
      }
    }


    if (newlyUnlocked.isNotEmpty) {
      await _saveUnlockedAchievements(newlyUnlocked);
    }
  }

  // Get the set of unlocked achievement IDs from Firestore
  Future<Set<String>> _getUnlockedAchievementIds() async {
    if (_userId.isEmpty) return {};
    final doc = await _firestore.collection('user_achievements').doc(_userId).get();
    if (doc.exists && doc.data()!.containsKey('unlocked')) {
      final unlocked = List<String>.from(doc.data()!['unlocked']);
      return unlocked.toSet();
    }
    return {};
  }

  // Save newly unlocked achievements to Firestore
  Future<void> _saveUnlockedAchievements(List<String> newlyUnlocked) async {
    if (_userId.isEmpty) return;
    await _firestore.collection('user_achievements').doc(_userId).set({
      'unlocked': FieldValue.arrayUnion(newlyUnlocked),
    }, SetOptions(merge: true));
  }
}
