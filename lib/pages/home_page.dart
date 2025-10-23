import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';

final _authService = AuthService();

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final teController = TextEditingController();

  @override
  void dispose() {
    teController.dispose();
    super.dispose();
  }

  Future<void> addHabit(String name) {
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
    return Scaffold(
      backgroundColor: const Color(0XFF435055),
      appBar: AppBar(
        backgroundColor: const Color(0xFF9AA488),
        title: const Text('Habitual'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              try {
                await _authService.signOut();
                if (!mounted) return;
                messenger.showSnackBar(
                  const SnackBar(content: Text('Signed out')),
                );
              } catch (e) {
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(content: Text('Sign out failed: $e')),
                );
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          children: [
            Row(children: <Widget> [
              Expanded(
                child: TextField(
                  style: const TextStyle(color: Color(0xFFA77882)),
                  controller: teController,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Enter a habit',
                    filled: true,
                    fillColor: Color(0xFFF9F9F9),
                  ),
                ),
              ),
              Expanded(
                child: TextButton(
                  style: ButtonStyle(
                    foregroundColor: WidgetStateProperty.all(const Color(0xFFA77882)),
                    backgroundColor: WidgetStateProperty.all(const Color(0xFFF9F9F9)),
                  ),
                  onPressed: () async {
                    final habit = teController.text.trim();
                    if (habit.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter a habit')),
                      );
                      return;
                    }
                    final messenger = ScaffoldMessenger.of(context);
                    try {
                      await addHabit(habit);
                      if (!mounted) return;
                      teController.clear();
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Habit added')),
                      );
                    } catch (e) {
                      if (!mounted) return;
                      messenger.showSnackBar(
                        SnackBar(content: Text('Failed to add habit: $e')),
                      );
                    }
                  },
                  child: const Text('Add Habit'),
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
      ),
    );
  }
}
