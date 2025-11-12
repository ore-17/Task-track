import 'package:flutter/material.dart';
import 'package:calendar_view/calendar_view.dart';

class MonthViewPage extends StatefulWidget {
  final EventController<Object?> controller;
  const MonthViewPage({Key? key, required this.controller}) : super(key: key);

  @override
  State<MonthViewPage> createState() => _MonthViewPageState();
}

class _MonthViewPageState extends State<MonthViewPage> {
  EventController<Object?> get _eventController => widget.controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habits By Month'),
      ),
      body: MonthView(
        headerStyle: HeaderStyle(
          headerTextStyle: TextStyle(color: Color(0xFF6C8EFF)), // changes header text color
        ),
        controller: _eventController,
        cellAspectRatio: 1.0,
        onEventTap: (event, date) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${event.title} tapped on $date')),
          );
        },
      ),
    );
  }
}
