import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final teController = TextEditingController();

  @override
  void dispose() {
    teController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Color(0XFF435055),
        appBar: AppBar(
          backgroundColor: Color(0xFF9AA488),
          title: const Text('Habitual'),
        ),
        
        body: Center(
          child: Row(children: <Widget> [
            Expanded(
              child: TextField(
                style: TextStyle(color: Color(0xFFA77882)),
                controller: teController,
                decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Enter a habit',
                filled: true,
                fillColor: Color(0xFFF9F9F9)
                ),
              ),
            ),
            Expanded(
              child: TextButton(
                style: ButtonStyle(
                  foregroundColor: WidgetStateProperty.all(Color(0xFFA77882)),
                  backgroundColor: WidgetStateProperty.all(Color(0xFFF9F9F9)),
                  
                ),
                onPressed: () { 
                  String habit = teController.text;
                  print(habit);
                  teController.clear();
                },
                child: Text('Add Habit'),
              ),
            ),
          ],)
        )
      ),
    );
  }
}