import 'package:flutter/material.dart';
import 'package:calendar_view/calendar_view.dart';
import 'habit_service.dart';

final calendarHabitController = EventController<Object?>();

class RecurranceRule {
  final Set<String> weekdays;
  final int weeks;
  final int months;

  RecurranceRule({
    required this.weekdays,
    required this.weeks,
    required this.months,
  });

  Map<String, dynamic> toMap() {
    return {
      'weekdays': weekdays.toList(),
      'weeks': weeks,
      'months': months,
    };
  }
  factory RecurranceRule.fromMap(Map<String, dynamic> map) {
    return RecurranceRule(
      weekdays: Set<String>.from(map['weekdays'] ?? []),
      weeks: map['weeks'] ?? 0,
      months: map['months'] ?? 0,
    );
  }
}

DateTime monthDateShift(DateTime specifiedDate, int monthRRule) {
  if (monthRRule == 0) return specifiedDate;

  int shiftedYear = specifiedDate.year + ((specifiedDate.month + monthRRule - 1) ~/ 12);
  int shiftedMonth = ((specifiedDate.month + monthRRule - 1) % 12) + 1;
  int daysInMonth = DateTime(shiftedYear, shiftedMonth + 1, 0).day;
  int shiftedDay = specifiedDate.day.clamp(1, daysInMonth);

  return DateTime(
    shiftedYear,
    shiftedMonth,
    shiftedDay,
    specifiedDate.hour,
    specifiedDate.minute,
    specifiedDate.second,
  );
}

int indexWeekday(String weekday) {
  switch (weekday) {
    case 'Mo':
      return 1;
    case 'Tu':
      return 2;
    case 'We':
      return 3;
    case 'Th':
      return 4;
    case 'Fr':
      return 5;
    case 'Sa':
      return 6;
    case 'Su':
      return 7;
    default:
      return 1;
  }
}

DateTime upcomingDay(DateTime specifiedDate, int weekdayInt) {
  int daysFromSpecifiedDate = (weekdayInt - specifiedDate.weekday + 7) % 7;
  return specifiedDate.add(Duration(days: daysFromSpecifiedDate));
}

Future<void> loadCalendarOnStartup(HabitService habitService) async {
  final habits = await habitService.getHabits().first;

  calendarHabitController.removeWhere((event) => true);

  for (final habit in habits) {
    if (habit.id != null) {
      final events = populateHabitOnCalendar(
        habitID: habit.id!,
        tempDate: habit.startDate ?? DateTime.now(),
        specifiedTime: habit.dueTime ?? TimeOfDay(hour: 8, minute: 0),
        rrule: habit.rrule,
        calendarHabitTitle: habit.name,
      );
      calendarHabitController.addAll(events);
    }
  }
}

List<CalendarEventData<Object?>> populateHabitOnCalendar({
  required String habitID,
  required DateTime tempDate,
  required TimeOfDay specifiedTime,
  required RecurranceRule? rrule,
  required String calendarHabitTitle,
}) {
    if (rrule == null) {
    return [
      CalendarEventData<Object?>(
        title: calendarHabitTitle,
        date: tempDate,
        startTime: DateTime(
          tempDate.year,
          tempDate.month,
          tempDate.day,
          specifiedTime.hour,
          specifiedTime.minute,
        ),
        endTime: DateTime(
          tempDate.year,
          tempDate.month,
          tempDate.day,
          specifiedTime.hour + 1,
          specifiedTime.minute,
        ),
        event: {'habitId': habitID},
      ),
    ];
  }

  List<CalendarEventData<Object?>> calendarHabitList = [];
  DateTime specifiedDate = tempDate;
  DateTime intervalDate = tempDate.subtract(Duration(days: tempDate.weekday - 1));
  final yearFromNow = DateTime(specifiedDate.year + 1, specifiedDate.month, specifiedDate.day);

  while (specifiedDate.isBefore(yearFromNow)) {
    for (final weekday in rrule.weekdays) {
      int weekdayInt = indexWeekday(weekday);
      DateTime specifiedWeekday = upcomingDay(intervalDate, weekdayInt);

      if (specifiedWeekday.isAfter(yearFromNow)) continue;

      calendarHabitList.add(CalendarEventData<Object?>(
        title: calendarHabitTitle,
        date: DateTime(
          specifiedWeekday.year,
          specifiedWeekday.month,
          specifiedWeekday.day,
        ),
        startTime: DateTime(
          specifiedWeekday.year,
          specifiedWeekday.month,
          specifiedWeekday.day,
          specifiedTime.hour,
          specifiedTime.minute,
        ),
        endTime: DateTime(
          specifiedWeekday.year,
          specifiedWeekday.month,
          specifiedWeekday.day,
          specifiedTime.hour + 1,
          specifiedTime.minute,
        ),
        event: {'habitId': habitID},
      ));
    }

    specifiedDate = monthDateShift(specifiedDate, rrule.months).add(Duration(days: rrule.weeks * 7));
    intervalDate = specifiedDate.subtract(Duration(days: specifiedDate.weekday - 1));
  }

  return calendarHabitList;
}

