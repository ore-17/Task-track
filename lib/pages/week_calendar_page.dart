import 'package:flutter/material.dart';
import 'package:calendar_view/calendar_view.dart';

class WeekViewPage extends StatefulWidget {
  final EventController<Object?> controller;
  const WeekViewPage({Key? key, required this.controller}) : super(key: key);

  @override
  State<WeekViewPage> createState() => _WeekViewPageState();
}

class _WeekViewPageState extends State<WeekViewPage> {
  EventController<Object?> get _eventController => widget.controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Habits By Week'),
      ),
      body: WeekView(
        controller: _eventController,
        headerStyle: HeaderStyle(
          headerTextStyle: TextStyle(color: Color(0xFF6C8EFF)), // changes header text color
        ),
        eventTileBuilder: (date, events, boundary, start, end) {
          final startEvent = events.first;
          return Container(
            width: boundary.width,
            height: boundary.height,
            alignment: Alignment.center,
            color: Colors.blue,
            child: Text(
              startEvent.title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          );
        },
        onEventTap: (events, date) {
          final event = events.first;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${event.title} tapped on $date')),
          );
        },
      ),
    );
  }
}
