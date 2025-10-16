import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  Future<void> addHabit(String name) { // add a new habit to Firestore database
    final collection = FirebaseFirestore.instance.collection('habits');
    return collection.add({
      'name': name,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteHabit(String docId) {
    final doc = FirebaseFirestore.instance.collection('habits').doc(docId);
    return doc.delete();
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
          child: Column(
            children: [
              Row(children: <Widget> [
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
                      addHabit(habit);
                      teController.clear();
                    },
                    child: Text('Add Habit'),
                  ),
                ),
              ],),
              
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                    .collection('habits')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) return Text('Error: ${snapshot.error}');
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final docs = snapshot.data?.docs ?? [];
                    if (docs.isEmpty) {
                      return const Center(
                        child: Text(
                          'Add some habits!',
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      );
                    }
                    return ListView.builder(
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final doc = docs[index];
                        final data = doc.data() as Map<String, dynamic>;
                        return ListTile(
                          title: Text(
                            data['name'] ?? '',
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: data['createdAt'] != null
                            ? Text(
                                (data['createdAt'] as Timestamp).toDate().toString(),
                                style: const TextStyle(color: Colors.white70),
                              )
                            : null,
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
                            onPressed: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete habit?'),
                                  content: Text('Delete "${data['name']}"?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(context).pop(false),
                                      child: const Text('Cancel'),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.of(context).pop(true),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                try {
                                  await deleteHabit(doc.id);
                                  if (!mounted) return;
                                  messenger.showSnackBar(
                                    const SnackBar(content: Text('Habit deleted')),
                                  );
                                } catch (e) {
                                  if (!mounted) return;
                                  messenger.showSnackBar(
                                    SnackBar(content: Text('Failed to delete: $e')),
                                  );
                                }
                              }
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        )
      ),
    );
  }
}