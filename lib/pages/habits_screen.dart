import 'package:flutter/material.dart';
// Removed unused cloud_firestore import
import '../models/habit_model.dart';
import '../services/habit_service.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/notification_service.dart';
import '../services/calendar_service.dart';

Future<RecurranceRule?> _selectRecurrance(BuildContext context) async {
    final List<String> weekdays = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];
    int selectedWeeks = 1;
    int selectedMonths = 0;
    Set<String> checkedDays = {};
    
    final rrule = await showDialog<RecurranceRule>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.pop(context, null),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                Navigator.pop(
                  context, 
                  RecurranceRule(
                    weekdays: checkedDays,
                    weeks: selectedWeeks,
                    months: selectedMonths,
                  ),
                );
                },
                child: const Text('OK')
                ),
            ],
          title: const Text('Repeat Habit'),
          content: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Choose weekdays:'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:[
                  ...weekdays.map((day){
                    return FilterChip(
                      label: Text(day),
                      selected: checkedDays.contains(day),
                      showCheckmark: true,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      onSelected: (bool selected) {
                        setState(() {
                          if (selected) {
                            checkedDays.add(day);
                          } else {
                            checkedDays.remove(day);
                          }
                        });
                      });
                  })
                ]

              ),
              SizedBox(height: 24),
              Text('Repeat every:'),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DropdownMenu<int>(
                    label: Text('Months'),
                    initialSelection: selectedMonths,
                    dropdownMenuEntries: [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
                      .map((monthNum) => DropdownMenuEntry(value: monthNum, label: '$monthNum'))
                      .toList(),
                      onSelected: (value) => setState(() => selectedMonths = value!),
                  ),
                  SizedBox(width: 56),
                  DropdownMenu<int>(
                    label: Text('Weeks'),
                    initialSelection: selectedWeeks,
                    dropdownMenuEntries: [0, 1, 2, 3, 4]
                      .map((weekNum) => DropdownMenuEntry(value: weekNum, label: '$weekNum'))
                      .toList(),
                      onSelected: (value) => setState(() => selectedWeeks = value!),
                  )
                ]
              )
            ]
          );
          }
        )
        );
      }
      );

      return rrule;
}

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  final HabitService _habitService = HabitService();
  final NotificationService _notificationService = NotificationService();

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
        child: Column(
          children: [
            // App Bar
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'My Habits',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  FloatingActionButton(
                    mini: true,
                    onPressed: () => _showAddHabitDialog(context),
                    backgroundColor: const Color(0xFF6C8EFF),
                    child: const Icon(Icons.add, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Weekly Progress Chart
Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
  child: Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withAlpha((0.05 * 255).round()),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: Colors.white.withAlpha((0.1 * 255).round()),
      ),
    ),
    child: StreamBuilder<List<HabitModel>>(
      stream: _habitService.getHabits(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C8EFF)),
            ),
          );
        }

        final habits = snapshot.data!;
        final data = _habitService.getCompletionData(habits, 7);
        final sortedDates = data.keys.toList()..sort();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Last 7 Days',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: BarChart(
                BarChartData(
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= sortedDates.length) {
                            return const SizedBox.shrink();
                          }
                          final day = ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                              [sortedDates[index].weekday % 7];
                          return Text(
                            day,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  barGroups: List.generate(sortedDates.length, (index) {
                    final date = sortedDates[index];
                    final count = data[date] ?? 0;
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: count.toDouble(),
                          width: 14,
                          borderRadius: BorderRadius.circular(4),
                          color: const Color(0xFF6C8EFF),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        );
      },
    ),
  ),
),



            // Habits List
            Expanded(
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

                  if (habits.isEmpty) {
                    return Center(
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
                            'Tap + to create your first habit',
                            style: TextStyle(
                                color: Colors.white.withAlpha((0.5 * 255).round()),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: habits.length,
                    itemBuilder: (context, index) {
                      final habit = habits[index];
                      return _buildHabitCard(habit);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

Widget _buildHabitCard(HabitModel habit) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: Colors.white.withAlpha((0.05 * 255).round()),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: Colors.white.withAlpha((0.1 * 255).round()),
      ),
    ),
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      leading: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF6C8EFF).withAlpha((0.2 * 255).round()),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.task_alt_rounded,
          color: Color(0xFF6C8EFF),
          size: 24,
        ),
      ),
      title: Text(
        habit.name,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                size: 14,
                color: const Color(0xFFFF6B6B),
              ),
              const SizedBox(width: 4),
              Text(
                'Streak: ${habit.streak} days',
                style: TextStyle(
                  color: Colors.white.withAlpha((0.6 * 255).round()),
                  fontSize: 12,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                _getFrequencyText(habit.frequency),
                style: TextStyle(
                  color: Colors.white.withAlpha((0.5 * 255).round()),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (habit.subtasks.isNotEmpty)
            ...habit.subtasks.map((sub) {
              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                checkColor: Colors.white,
                activeColor: const Color(0xFF6C8EFF),
                title: Text(
                  sub['title'],
                  style: TextStyle(
                    color: Colors.white.withAlpha(
                        (sub['isDone'] ? 0.4 : 0.9) * 255 ~/ 1),
                    decoration: sub['isDone']
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                value: sub['isDone'],
                onChanged: (val) async {
                  if (habit.id != null) {
                    await _habitService.toggleSubtask(
                        habit.id!, sub['title'], sub['isDone']);
                    setState(() {});
                  }
                },
              );
            }).toList(),
          TextButton.icon(
            onPressed: () async {
              final controller = TextEditingController();
              await showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  backgroundColor: const Color(0xFF1A1F24),
                  title: const Text('Add Subtask',
                      style: TextStyle(color: Colors.white)),
                  content: TextField(
                    controller: controller,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Subtask title',
                      hintStyle: TextStyle(color: Colors.white54),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel',
                          style: TextStyle(color: Colors.white70)),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        if (controller.text.trim().isNotEmpty &&
                            habit.id != null) {
                          await _habitService.addSubtask(
                              habit.id!, controller.text.trim());
                          if (context.mounted) Navigator.pop(context);
                          setState(() {});
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C8EFF),
                      ),
                      child: const Text('Add'),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.add, color: Color(0xFF6C8EFF)),
            label: const Text(
              'Add Subtask',
              style: TextStyle(color: Color(0xFF6C8EFF)),
            ),
          ),
          SwitchListTile(
  contentPadding: EdgeInsets.zero,
  title: const Text(
    'Daily Reminder',
    style: TextStyle(color: Colors.white70, fontSize: 14),
  ),
  value: habit.hasReminder ?? false,
  activeColor: const Color(0xFF6C8EFF),
  onChanged: (value) async {
    if (habit.id != null) {
      if (value) {
        // Schedule a test notification in 10 seconds
        await _notificationService.scheduleDailyReminder(
      habit.id!,
      habit.name,
      'Don’t forget to complete your habit today!',
      hour: 8,
      minute: 0,
        );
      } else {
        //await _notificationService.cancelNotification(habit.id!);
      await _notificationService.cancelReminder(habit.id!);
      }

      setState(() {
    final updatedHabit = habit.copyWith(hasReminder: value);
    _habitService.updateHabit(updatedHabit);
    });

    }
  },
),

        ],
      ),
      trailing: PopupMenuButton<String>(
        icon: Icon(Icons.more_vert,
            color: Colors.white.withAlpha((0.6 * 255).round())),
        color: const Color(0xFF1A1F24),
        onSelected: (value) async {
          if (value == 'edit') {
            _showEditHabitDialog(context, habit);
          } else if (value == 'delete') {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                backgroundColor: const Color(0xFF1A1F24),
                title: const Text(
                  'Delete Habit?',
                  style: TextStyle(color: Colors.white),
                ),
                content: Text(
                  'Are you sure you want to delete "${habit.name}"?',
                  style: const TextStyle(color: Colors.white70),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel',
                        style: TextStyle(color: Colors.white70)),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                    ),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            );
            if (confirm == true && habit.id != null) {
              await _habitService.deleteHabit(habit.id!);

              calendarHabitController.removeWhere((event) {
                final data = event.event;
                if (data is Map<String, dynamic>) {
                  return data['habitId'] == habit.id;
                }
                return false;
              });

              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Habit deleted'),
                  backgroundColor: Color(0xFF6C8EFF),
                ),
              );
            }
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit, color: Colors.white70, size: 20),
                SizedBox(width: 12),
                Text('Edit', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete, color: Colors.redAccent, size: 20),
                SizedBox(width: 12),
                Text('Delete', style: TextStyle(color: Colors.redAccent)),
              ],
            ),
          ),
        ],
      ),
      onTap: () => _showEditHabitDialog(context, habit),
    ),
  );
}
  

  void _showAddHabitDialog(BuildContext context) {
    _showHabitDialog(context, null);
  }

  void _showEditHabitDialog(BuildContext context, HabitModel habit) {
    _showHabitDialog(context, habit);
  }

  void _showHabitDialog(BuildContext context, HabitModel? existingHabit) {
    final nameController = TextEditingController(text: existingHabit?.name ?? '');
    HabitFrequency selectedFrequency = existingHabit?.frequency ?? HabitFrequency.daily;
    List<int> selectedCustomDays = List.from(existingHabit?.customDays ?? []);
    DateTime? selectedDate = existingHabit?.startDate; 
    TimeOfDay? selectedTime = existingHabit?.dueTime; 
    RecurranceRule? habitRecurrence;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1A1F24),
          title: Text(
            existingHabit == null ? 'Create Habit' : 'Edit Habit',
            style: const TextStyle(color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Habit Name',
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                      fillColor: Colors.white.withAlpha((0.1 * 255).round()),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.white.withAlpha((0.3 * 255).round())),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.white.withAlpha((0.3 * 255).round())),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF6C8EFF), width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Frequency',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                // Frequency Options
                _buildFrequencyOption(
                  context,
                  'Daily',
                  HabitFrequency.daily,
                  selectedFrequency,
                  () => setDialogState(() => selectedFrequency = HabitFrequency.daily),
                ),
                _buildFrequencyOption(
                  context,
                  'Weekly',
                  HabitFrequency.weekly,
                  selectedFrequency,
                  () => setDialogState(() => selectedFrequency = HabitFrequency.weekly),
                ),
                _buildFrequencyOption(
                  context,
                  'Custom',
                  HabitFrequency.custom,
                  selectedFrequency,
                  () => setDialogState(() => selectedFrequency = HabitFrequency.custom),
                ),
                // Custom Days Selector
                if (selectedFrequency == HabitFrequency.custom) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Select Days',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'
                    ].asMap().entries.map((entry) {
                      final index = entry.key;
                      final day = entry.value;
                      final isSelected = selectedCustomDays.contains(index);
                      return GestureDetector(
                        onTap: () {
                          setDialogState(() {
                            if (isSelected) {
                              selectedCustomDays.remove(index);
                            } else {
                              selectedCustomDays.add(index);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                              color: isSelected
                                ? const Color(0xFF6C8EFF).withAlpha((0.3 * 255).round())
                                : Colors.white.withAlpha((0.1 * 255).round()),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFF6C8EFF)
                                  : Colors.white.withAlpha((0.3 * 255).round()),
                            ),
                          ),
                              child: Text(
                              day,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.white.withAlpha((0.6 * 255).round()),
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                              ),
                            ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 16),


              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C8EFF),
                ),
                onPressed: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: selectedDate ?? DateTime.now(),
                    firstDate: DateTime(2025),
                    lastDate: DateTime(2200),
                  );
                  if (pickedDate != null) {
                    setDialogState(() => selectedDate = pickedDate);
                  }
                },
                child: Text(
                  selectedDate != null
                      ? 'Complete By: ${selectedDate!.month}/${selectedDate!.day}/${selectedDate!.year}'
                      : 'Select Complete-by Date',
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C8EFF),
                ),
                onPressed: () async {
                  final pickedTime = await showTimePicker(
                    context: context,
                    initialTime: selectedTime ?? TimeOfDay.now(),
                  );
                  if (pickedTime != null) {
                    setDialogState(() => selectedTime = pickedTime);
                  }
                },
                child: Text(
                  selectedTime != null
                      ? 'Complete By Time: ${selectedTime!.format(context)}'
                      : 'Select Complete-by Time',
                ),
              ),

              const SizedBox(height: 16),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C8EFF),
                ),
                onPressed: () async {
                  final bool? isRecurring = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: const Color(0xFF1A1F24),
                      title: const Text('Is this habit repeating?', style: TextStyle(color: Colors.white)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('No', style: TextStyle(color: Colors.white70)),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Yes', style: TextStyle(color: Colors.white70)),
                        ),
                      ],
                    ),
                  );

                  if (isRecurring != null && isRecurring) {
                    // Open your recurrence picker
                    habitRecurrence = await _selectRecurrance(context);

                    // If the user cancels the picker, do nothing
                    if (!mounted) return;
                    if (habitRecurrence == null) {
                      return;
                    }
                  } else {
                    habitRecurrence = null;
                  }
                },
                child: const Text('Set Recurrence'),
              ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter a habit name'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  return;
                }

                if (selectedFrequency == HabitFrequency.custom && selectedCustomDays.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please select at least one day'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                  return;
                }

                final habit = HabitModel(
                  id: existingHabit?.id,
                  name: name,
                  frequency: selectedFrequency,
                  customDays: selectedCustomDays,
                  streak: existingHabit?.streak ?? 0,
                  createdAt: existingHabit?.createdAt ?? DateTime.now(),
                  userId: _habitService.userId,
                  completedDates: existingHabit?.completedDates ?? [],
                  startDate: selectedDate,
                  endDate: selectedDate?.add(Duration(hours: 1)),
                  dueTime: selectedTime,
                  rrule: habitRecurrence,
                );

                String? habitId;

                if (existingHabit == null) {
                  habitId = await _habitService.createHabit(habit);
                } else {
                  await _habitService.updateHabit(habit);
                  habitId = habit.id;
                }

                if (habitId != null) {
                  if (existingHabit != null) {
                    calendarHabitController.removeWhere((event) {
                      final data = event.event;
                      return data is Map<String, dynamic> && data['habitId'] == habitId;
                    });
                  }

                  final events = populateHabitOnCalendar(
                    habitID: habitId,
                    tempDate: habit.startDate ?? DateTime.now(),
                    specifiedTime: habit.dueTime ?? TimeOfDay(hour: 8, minute: 0),
                    rrule: habit.rrule,
                    calendarHabitTitle: habit.name,
                  );

                  calendarHabitController.addAll(events);
                }


                if (!mounted) return;
                Navigator.of(this.context).pop();
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(
                      existingHabit == null ? 'Habit created!' : 'Habit updated!',
                    ),
                    backgroundColor: const Color(0xFF6C8EFF),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6C8EFF),
              ),
              child: Text(existingHabit == null ? 'Create' : 'Update'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFrequencyOption(
    BuildContext context,
    String label,
    HabitFrequency frequency,
    HabitFrequency selected,
    VoidCallback onTap,
  ) {
    final isSelected = selected == frequency;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
      color: isSelected
        ? const Color(0xFF6C8EFF).withAlpha((0.3 * 255).round())
        : Colors.white.withAlpha((0.05 * 255).round()),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
      color: isSelected
        ? const Color(0xFF6C8EFF)
        : Colors.white.withAlpha((0.2 * 255).round()),
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: isSelected ? const Color(0xFF6C8EFF) : Colors.white.withAlpha((0.5 * 255).round()),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white.withAlpha((0.7 * 255).round()),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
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