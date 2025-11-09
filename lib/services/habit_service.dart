import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/habit_model.dart';
import 'auth_service.dart';


class HabitService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final AuthService _authService = AuthService();


  String get _userId => _authService.currentUserId ?? '';
  
  // Expose userId for external access (for habit creation)
  String get userId => _userId;

  // Get all habits for current user
  Stream<List<HabitModel>> getHabits() {
    // Debug log: method entry
    print('[HabitService] getHabits called for userId=$_userId');
    return _firestore
        .collection('habits')
        .where('userId', isEqualTo: _userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      // Debug log: snapshot event
      print('[HabitService] getHabits snapshot docs=${snapshot.docs.length}');
      return snapshot.docs
          .map((doc) => HabitModel.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  // Create a new habit
  Future<void> createHabit(HabitModel habit) async {
    // Debug log: method entry
    print('[HabitService] createHabit called name=${habit.name} freq=${habit.frequency.name} userId=$_userId');
    final habitData = habit.toMap();
    habitData['userId'] = _userId;
    try {
      final ref = await _firestore.collection('habits').add(habitData);
      // Debug log: success
      print('[HabitService] createHabit success id=${ref.id}');
    } catch (e) {
      // Debug log: error
      print('[HabitService] createHabit error $e');
      rethrow;
    }
  }

  // Update an existing habit
  Future<void> updateHabit(HabitModel habit) async {
    // Debug log: method entry
    print('[HabitService] updateHabit called id=${habit.id} name=${habit.name}');
    if (habit.id == null) {
      print('[HabitService] updateHabit aborted: habit.id is null');
      return;
    }
    try {
      await _firestore.collection('habits').doc(habit.id).update(habit.toMap());
      // Debug log: success
      print('[HabitService] updateHabit success id=${habit.id}');
    } catch (e) {
      // Debug log: error
      print('[HabitService] updateHabit error $e');
      rethrow;
    }
  }

  // Delete a habit
  Future<void> deleteHabit(String habitId) async {
    // Debug log: method entry
    print('[HabitService] deleteHabit called id=$habitId');
    try {
      await _firestore.collection('habits').doc(habitId).delete();
      // Debug log: success
      print('[HabitService] deleteHabit success id=$habitId');
    } catch (e) {
      // Debug log: error
      print('[HabitService] deleteHabit error $e');
      rethrow;
    }
  }

  // Mark habit as completed for today
  Future<void> completeHabit(String habitId) async {
    // Debug log: method entry
    print('[HabitService] completeHabit called id=$habitId');
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    final habitDoc = await _firestore.collection('habits').doc(habitId).get();
    if (!habitDoc.exists) {
      print('[HabitService] completeHabit aborted: habit not found id=$habitId');
      return;
    }

  final habit = HabitModel.fromMap(habitId, habitDoc.data()!);
    final completedDates = List<DateTime>.from(habit.completedDates);
    
    // Check if already completed today
    final alreadyCompleted = completedDates.any(
      (date) => date.year == today.year && date.month == today.month && date.day == today.day,
    );

    if (alreadyCompleted) {
      print('[HabitService] completeHabit skipped: already completed today id=$habitId');
      return;
    }

    // Add today's completion
    completedDates.add(today);

    // Calculate streak
    int newStreak = _calculateStreak(completedDates, habit.frequency, habit.customDays);

    await _firestore.collection('habits').doc(habitId).update({
      'completedDates': completedDates.map((date) => Timestamp.fromDate(date)).toList(),
      'streak': newStreak,
    });
    // Debug log: success
    print('[HabitService] completeHabit success id=$habitId newStreak=$newStreak');
  }

  // Uncomplete habit for today
  Future<void> uncompleteHabit(String habitId) async {
    // Debug log: method entry
    print('[HabitService] uncompleteHabit called id=$habitId');
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    final habitDoc = await _firestore.collection('habits').doc(habitId).get();
    if (!habitDoc.exists) {
      print('[HabitService] uncompleteHabit aborted: habit not found id=$habitId');
      return;
    }

  final habit = HabitModel.fromMap(habitId, habitDoc.data()!);
    final completedDates = List<DateTime>.from(habit.completedDates);
    
    // Remove today's completion
    completedDates.removeWhere(
      (date) => date.year == today.year && date.month == today.month && date.day == today.day,
    );

    // Recalculate streak
    int newStreak = _calculateStreak(completedDates, habit.frequency, habit.customDays);

    await _firestore.collection('habits').doc(habitId).update({
      'completedDates': completedDates.map((date) => Timestamp.fromDate(date)).toList(),
      'streak': newStreak,
    });
    // Debug log: success
    print('[HabitService] uncompleteHabit success id=$habitId newStreak=$newStreak');
  }

  // Calculate streak based on frequency and completed dates
  int _calculateStreak(List<DateTime> completedDates, HabitFrequency frequency, List<int> customDays) {
    if (completedDates.isEmpty) return 0;

    final sortedDates = List<DateTime>.from(completedDates)..sort((a, b) => b.compareTo(a));
    int streak = 0;
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    
    // Check if completed today
    final completedToday = sortedDates.any(
      (d) => d.year == todayOnly.year && d.month == todayOnly.month && d.day == todayOnly.day,
    );

    if (!completedToday && sortedDates.isNotEmpty) {
      // If not completed today, start from yesterday
      DateTime checkDate = todayOnly.subtract(const Duration(days: 1));
      int daysBack = 1;
      
      while (daysBack <= 365) { // Limit to 1 year
        final found = sortedDates.any(
          (d) => d.year == checkDate.year && d.month == checkDate.month && d.day == checkDate.day,
        );

        if (!found) {
          // Streak broken
          break;
        }

        // Check if this date should have the habit completed based on frequency
        bool shouldHaveCompleted = false;
        if (frequency == HabitFrequency.daily) {
          shouldHaveCompleted = true;
        } else if (frequency == HabitFrequency.weekly) {
          // Check if this was a week ago from today
          final daysSinceToday = daysBack;
          if (daysSinceToday % 7 == 0) {
            shouldHaveCompleted = true;
          }
        } else if (frequency == HabitFrequency.custom) {
          final weekday = checkDate.weekday % 7; // 0 = Sunday, 6 = Saturday
          if (customDays.contains(weekday)) {
            shouldHaveCompleted = true;
          }
        }

        if (shouldHaveCompleted) {
          streak++;
        }

        // Move to previous day
        checkDate = checkDate.subtract(const Duration(days: 1));
        daysBack++;
      }
    } else if (completedToday) {
      // If completed today, count backwards from today
      streak = 1; // Count today
      DateTime checkDate = todayOnly.subtract(const Duration(days: 1));
      int daysBack = 1;
      
      while (daysBack <= 365) { // Limit to 1 year
        final found = sortedDates.any(
          (d) => d.year == checkDate.year && d.month == checkDate.month && d.day == checkDate.day,
        );

        // Check if this date should have the habit completed based on frequency
        bool shouldHaveCompleted = false;
        if (frequency == HabitFrequency.daily) {
          shouldHaveCompleted = true;
        } else if (frequency == HabitFrequency.weekly) {
          final daysSinceToday = daysBack;
          if (daysSinceToday % 7 == 0) {
            shouldHaveCompleted = true;
          }
        } else if (frequency == HabitFrequency.custom) {
          final weekday = checkDate.weekday % 7;
          if (customDays.contains(weekday)) {
            shouldHaveCompleted = true;
          }
        }

        if (shouldHaveCompleted && found) {
          streak++;
          checkDate = checkDate.subtract(const Duration(days: 1));
          daysBack++;
        } else if (shouldHaveCompleted && !found) {
          // Should have been completed but wasn't - streak broken
          break;
        } else {
          // Not a required day, just skip it
          checkDate = checkDate.subtract(const Duration(days: 1));
          daysBack++;
        }
      }
    }

    return streak;
  }

  // Get completion data for the last N days for charts
  /*Map<DateTime, int> getCompletionData(List<HabitModel> habits, int days) {
    final now = DateTime.now();
    final data = <DateTime, int>{};

    for (int i = 0; i < days; i++) {
      final date = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      int count = 0;

      for (final habit in habits) {
        final completed = habit.completedDates.any(
          (d) => d.year == date.year && d.month == date.month && d.day == date.day,
        );
        if (completed) count++;
      }

      data[date] = count;
    }

    return data;
  }
}


Future<void> addSubtask(String habitId, String title) async {
  try {
    final docRef = FirebaseFirestore.instance.collection('habits').doc(habitId);
    await docRef.update({
      'subtasks': FieldValue.arrayUnion([
        {'title': title, 'isDone': false}
      ])
    });
  } catch (e) {
    print('Error adding subtask: $e');
  }
}

Future<void> toggleSubtask(String habitId, String title, bool currentValue) async {
  try {
    final docRef = FirebaseFirestore.instance.collection('habits').doc(habitId);
    final doc = await docRef.get();

    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      final subtasks = List<Map<String, dynamic>>.from(data['subtasks'] ?? []);

      final index = subtasks.indexWhere((s) => s['title'] == title);
      if (index != -1) {
        subtasks[index]['isDone'] = !currentValue;
        await docRef.update({'subtasks': subtasks});
      }
    }
  } catch (e) {
    print('Error toggling subtask: $e');
  }
}

Future<void> deleteSubtask(String habitId, String title) async {
  try {
    final docRef = FirebaseFirestore.instance.collection('habits').doc(habitId);
    final doc = await docRef.get();

    if (doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      final subtasks = List<Map<String, dynamic>>.from(data['subtasks'] ?? []);
      subtasks.removeWhere((s) => s['title'] == title);
      await docRef.update({'subtasks': subtasks});
    }
  } catch (e) {
    print('Error deleting subtask: $e');
  }
}
*/

  // Get completion data for the last N days for charts
  Map<DateTime, int> getCompletionData(List<HabitModel> habits, int days) {
    final now = DateTime.now();
    final data = <DateTime, int>{};

    for (int i = 0; i < days; i++) {
      final date = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      int count = 0;

      for (final habit in habits) {
        final completed = habit.completedDates.any(
          (d) => d.year == date.year && d.month == date.month && d.day == date.day,
        );
        if (completed) count++;
      }

      data[date] = count;
    }

    return data;
  }

  // --- SUBTASK FUNCTIONS BELOW ---

  Future<void> addSubtask(String habitId, String title) async {
    try {
      final docRef = _firestore.collection('habits').doc(habitId);
      await docRef.update({
        'subtasks': FieldValue.arrayUnion([
          {'title': title, 'isDone': false}
        ])
      });
    } catch (e) {
      print('Error adding subtask: $e');
    }
  }

  Future<void> toggleSubtask(String habitId, String title, bool currentValue) async {
    try {
      final docRef = _firestore.collection('habits').doc(habitId);
      final doc = await docRef.get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final subtasks = List<Map<String, dynamic>>.from(data['subtasks'] ?? []);

        final index = subtasks.indexWhere((s) => s['title'] == title);
        if (index != -1) {
          subtasks[index]['isDone'] = !currentValue;
          await docRef.update({'subtasks': subtasks});
        }
      }
    } catch (e) {
      print('Error toggling subtask: $e');
    }
  }

  Future<void> deleteSubtask(String habitId, String title) async {
    try {
      final docRef = _firestore.collection('habits').doc(habitId);
      final doc = await docRef.get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final subtasks = List<Map<String, dynamic>>.from(data['subtasks'] ?? []);
        subtasks.removeWhere((s) => s['title'] == title);
        await docRef.update({'subtasks': subtasks});
      }
    } catch (e) {
      print('Error deleting subtask: $e');
    }
  }
}

