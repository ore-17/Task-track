import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_web/services/calendar_service.dart';
import 'package:intl/intl.dart';
import '../models/habit_model.dart';
import '../services/habit_service.dart';
import '../services/achievement_service.dart';
import 'day_calendar_page.dart';
import 'week_calendar_page.dart';
import 'month_calendar_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HabitService _habitService = HabitService();
  final AchievementService _achievementService = AchievementService();

  @override
  void initState() {
    super.initState();

    loadCalendarOnStartup(_habitService);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF1A1F24),
            const Color(0xFF0F1419),
          ],
        ),
      ),
      child: SafeArea(
        child: StreamBuilder<List<HabitModel>>(
          stream: _habitService.getHabits(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C8EFF)),
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Error: ${snapshot.error}',
                  style: const TextStyle(color: Colors.white70),
                ),
              );
            }

            final habits = snapshot.data ?? [];
            _achievementService.checkAndUnlockAchievements(habits);

            final today = DateTime.now();
            final dayOfWeekMap = {1: 'Mo', 2: 'Tu', 3: 'We', 4: 'Th', 5: 'Fr', 6: 'Sa', 7: 'Su'};
            final todayString = dayOfWeekMap[today.weekday];
/*
            //final todaysHabits = habits.where((habit) {
              final todaysHabits = habits.where((habit) {
              if (habit.isSuspended) return false;
              switch (habit.frequency) {
                case HabitFrequency.daily:
                  return true; // Always show daily habits
                case HabitFrequency.weekly:
                  return true; // Show weekly habits every day
                case HabitFrequency.custom:
                  return true;
                  // Show if the custom rule's weekdays contain today's weekday string
                  //if (habit.rrule == null || habit.rrule!.weekdays.isEmpty) return false;
                  //return habit.rrule!.weekdays.contains(todayString);
                default:
                  return false;
              }
            }).toList();
*/
final todaysHabits = habits.where((habit) {
  if (habit.isSuspended) return false;

  switch (habit.frequency) {
    case HabitFrequency.daily:
      return true;

    case HabitFrequency.weekly:
      return true;

    case HabitFrequency.custom:
      if (habit.rrule == null || habit.rrule!.weekdays.isEmpty) return false;
      return habit.rrule!.weekdays.contains(todayString);

    // ignore: unreachable_switch_default
    default:
      return false;
  }
}).toList();

            return CustomScrollView(
              slivers: [
                // App Bar
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Habitual',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 1.2,
                              ),
                            ),
                            Text(
                              DateFormat('EEEE, MMMM d').format(DateTime.now()),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withAlpha((0.6 * 255).round()),
                              ),
                            ),
                          ],
                        ),
                        PopupMenuButton<String>(
                          onSelected: (value) {
                            switch (value) {
                              case 'daily':
                                Navigator.push(context, MaterialPageRoute(
                                builder: (context) => DayViewPage(
                                  controller: calendarHabitController
                                ),
                                ));
                                break;
                              case 'weekly':
                                Navigator.push(context, MaterialPageRoute(
                                builder: (context) => WeekViewPage(
                                  controller: calendarHabitController
                                ),
                                ));
                                break;
                              case 'monthly':
                                Navigator.push(context, MaterialPageRoute(
                                builder: (context) => MonthViewPage(
                                  controller: calendarHabitController
                                ),
                                ));
                                break;
                            }
                          },
                          itemBuilder: (BuildContext context) => [
                            const PopupMenuItem(
                              value: 'daily',
                              child: Text('Daily View'),
                            ),
                            const PopupMenuItem(
                              value: 'weekly',
                              child: Text('Weekly View'),
                            ),
                            const PopupMenuItem(
                              value: 'monthly',
                              child: Text('Monthly View'),
                            ),
                          ],
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6C8EFF).withAlpha((0.2 * 255).round()),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFF6C8EFF).withAlpha((0.3 * 255).round()),
                              ),
                            ),
                            child: const Icon(
                              Icons.today_rounded,
                              color: Color(0xFF6C8EFF),
                              size: 28,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Streak Section
                if (habits.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _buildStreakSection(habits, todaysHabits),
                  ),

                // Charts Section
                if (habits.isNotEmpty)
                  SliverToBoxAdapter(
                    child: _buildChartsSection(habits),
                  ),

                // Habits List Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                    child: Text(
                      todaysHabits.isEmpty ? 'Your Habits' : 'Today\'s Habits',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

                // Habits List
                if (todaysHabits.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_task_rounded,
                            size: 80,
                            color: Colors.white.withAlpha((0.3 * 255).round()),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'No habits yet',
                            style: TextStyle(
                              color: Colors.white.withAlpha((0.7 * 255).round()),
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No habits scheduled for today!',
                            style: TextStyle(
                              color: Colors.white.withAlpha((0.5 * 255).round()),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final habit = todaysHabits[index];
                        return _buildHabitCard(habit);
                      },
                      childCount: todaysHabits.length,
                    ),
                  ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 20),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStreakSection(List<HabitModel> allHabits, List<HabitModel> todaysHabits) {
    final totalStreak = allHabits.fold<int>(0, (acc, habit) => acc + habit.streak);
    final maxStreak = allHabits.isEmpty ? 0 : allHabits.map((h) => h.streak).reduce((a, b) => a > b ? a : b);
    final completedToday = todaysHabits.where((h) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      return h.completedDates.any(
        (d) => d.year == today.year && d.month == today.month && d.day == today.day,
      );
    }).length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFF6C8EFF).withAlpha((0.2 * 255).round()),
            const Color(0xFF8B7FFF).withAlpha((0.15 * 255).round()),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF6C8EFF).withAlpha((0.3 * 255).round()),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatCard(
            icon: Icons.local_fire_department_rounded,
            value: maxStreak.toString(),
            label: 'Best Streak',
            color: const Color(0xFFFF6B6B),
          ),
          _buildStatCard(
            icon: Icons.trending_up_rounded,
            value: totalStreak.toString(),
            label: 'Total Streak',
            color: const Color(0xFF4ECDC4),
          ),
          _buildStatCard(
            icon: Icons.check_circle_rounded,
            value: '$completedToday/${todaysHabits.length}',
            label: 'Today',
            color: const Color(0xFF6C8EFF),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withAlpha((0.2 * 255).round()),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withAlpha((0.6 * 255).round()),
          ),
        ),
      ],
    );
  }

  Widget _buildChartsSection(List<HabitModel> habits) {
    final completionData = _habitService.getCompletionData(habits, 7);
    final chartData = completionData.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    final habitColors = [
      const Color(0xFF6C8EFF),
      const Color(0xFFFF6B6B),
      const Color(0xFF4ECDC4),
      const Color(0xFFFFD93D),
      const Color(0xFF95E1D3),
      const Color(0xFFF38181),
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha((0.05 * 255).round()),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'Progress Overview',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                clipData: FlClipData.all(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Colors.white.withAlpha((0.1 * 255).round()),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= 0 && value.toInt() < chartData.length) {
                          final date = chartData[value.toInt()].key;
                          return Text(
                            DateFormat('E').format(date),
                            style: TextStyle(
                              color: Colors.white.withAlpha((0.6 * 255).round()),
                              fontSize: 10,
                            ),
                          );
                        }
                        return const Text('');
                      },
                      reservedSize: 30,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: TextStyle(
                            color: Colors.white.withAlpha((0.6 * 255).round()),
                            fontSize: 10,
                          ),
                        );
                      },
                      reservedSize: 40,
                    ),
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(
                    color: Colors.white.withAlpha((0.1 * 255).round()),
                  ),
                ),
                minX: 0,
                maxX: (chartData.length - 1).toDouble(),
                minY: 0,
                maxY: habits.length.toDouble() + 1,
                lineBarsData: [
                  LineChartBarData(
                    spots: chartData.asMap().entries.map((e) {
                      return FlSpot(e.key.toDouble(), e.value.value.toDouble());
                    }).toList(),
                    isCurved: true,
                    preventCurveOverShooting: true,
                    color: const Color(0xFF6C8EFF),
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFF6C8EFF).withAlpha((0.2 * 255).round()),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Legend
          Wrap(
            spacing: 20,
            runSpacing: 10,
            children: habits.asMap().entries.map((entry) {
              final index = entry.key;
              final habit = entry.value;
              final color = habitColors[index % habitColors.length];
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    habit.name,
                    style: TextStyle(
                      color: Colors.white.withAlpha((0.8 * 255).round()),
                      fontSize: 12,
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHabitCard(HabitModel habit) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final isCompleted = habit.completedDates.any(
      (d) => d.year == today.year && d.month == today.month && d.day == today.day,
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha((0.05 * 255).round()),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted
              ? const Color(0xFF4ECDC4).withAlpha((0.5 * 255).round())
              : Colors.white.withAlpha((0.1 * 255).round()),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: GestureDetector(
          onTap: () async {
            if (isCompleted) {
              await _habitService.uncompleteHabit(habit.id!);
            } else {
              await _habitService.completeHabit(habit.id!);
            }
          },
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isCompleted
                  ? const Color(0xFF4ECDC4).withAlpha((0.2 * 255).round())
                  : Colors.white.withAlpha((0.1 * 255).round()),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCompleted
                    ? const Color(0xFF4ECDC4)
                    : Colors.white.withAlpha((0.3 * 255).round()),
                width: 2,
              ),
            ),
            child: Icon(
              isCompleted ? Icons.check_rounded : Icons.circle_outlined,
              color: isCompleted ? const Color(0xFF4ECDC4) : Colors.white.withAlpha((0.5 * 255).round()),
              size: 24,
            ),
          ),
        ),
        title: Text(
          habit.name,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            decoration: isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Row(
          children: [
            if (habit.streak > 0) ...[
              const Icon(
                Icons.local_fire_department_rounded,
                size: 14,
                color: Color(0xFFFF6B6B),
              ),
              const SizedBox(width: 4),
              Text(
                '${habit.streak} day streak',
                style: TextStyle(
                  color: Colors.white.withAlpha((0.6 * 255).round()),
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 12),
            ],
            Text(
              _getFrequencyText(habit.frequency),
              style: TextStyle(
                color: Colors.white.withAlpha((0.5 * 255).round()),
                fontSize: 12,
              ),
            ),
          ],
        ),
        
        //trailing: Icon(
          //Icons.chevron_right_rounded,
          //color: Colors.white.withAlpha((0.3 * 255).round()),
        //),
        trailing: PopupMenuButton<String>(
  icon: Icon(Icons.more_vert, color: Colors.white.withAlpha((0.6 * 255).round())),
  color: const Color(0xFF1A1F24),
  onSelected: (value) async {
    if (habit.id == null) return;

    if (value == 'suspend') {
      await _habitService.updateHabit(habit.id!, {'isSuspended': true});
    } else if (value == 'unsuspend') {
      await _habitService.updateHabit(habit.id!, {'isSuspended': false});
    }
    setState(() {});
  },
  itemBuilder: (context) => [
    PopupMenuItem(
      value: habit.isSuspended ? 'unsuspend' : 'suspend',
      child: Row(
        children: [
          Icon(
            habit.isSuspended ? Icons.play_arrow : Icons.pause,
            color: Colors.white70,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            habit.isSuspended ? 'Resume Habit' : 'Suspend Habit',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    ),
  ],
),


        onTap: () {
          // Navigate to edit habit screen
        },
      ),
    );
  }

  String _getFrequencyText(HabitFrequency frequency) {
    switch (frequency) {
      case HabitFrequency.daily:
        return 'Daily';
      case HabitFrequency.weekly:
        return 'Weekly';
      case HabitFrequency.custom:
        return 'Custom';
    }
  }
}