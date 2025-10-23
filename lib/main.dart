import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_web/pages/auth_gate.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// pages/home_page.dart moved; AuthGate is used as app entry

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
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
    return const MaterialApp(
      home: AuthGate(),
    );
  }
}