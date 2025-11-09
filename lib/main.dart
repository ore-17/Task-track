import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_web/pages/auth_gate.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';

// pages/home_page.dart moved; AuthGate is used as app entry

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize local notifications
  await NotificationService().init();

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

  // Future<void> addHabit(String name) { // add a new habit to Firestore database
  //   final collection = FirebaseFirestore.instance.collection('habits');
  //   return collection.add({
  //     'name': name,
  //     'createdAt': FieldValue.serverTimestamp(),
  //   });
  // }

  // Future<void> deleteHabit(String docId) {
  //   final doc = FirebaseFirestore.instance.collection('habits').doc(docId);
  //   return doc.delete();
  // }
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habitual',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C8EFF),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF1A1F24),
      ),
      home: const AuthGate(),
    );
  }
}