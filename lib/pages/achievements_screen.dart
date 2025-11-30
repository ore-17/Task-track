import 'package:flutter/material.dart';
import '../models/achievement_model.dart';
import '../services/achievement_service.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AchievementService achievementService = AchievementService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
        backgroundColor: const Color(0xFF1A1F24),
      ),
      backgroundColor: const Color(0xFF0F1419),
      body: StreamBuilder<List<Achievement>>(
        stream: achievementService.getAchievements(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.white)));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No achievements to display.', style: TextStyle(color: Colors.white)));
          }

          final achievements = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              final achievement = achievements[index];
              return Card(
                color: achievement.isUnlocked ? Colors.green.withOpacity(0.3) : const Color(0xFF1A1F24),
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                child: ListTile(
                  leading: Icon(
                    achievement.icon,
                    color: achievement.isUnlocked ? Colors.greenAccent : Colors.white54,
                    size: 40,
                  ),
                  title: Text(
                    achievement.title,
                    style: TextStyle(
                      color: achievement.isUnlocked ? Colors.white : Colors.white70,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    achievement.description,
                    style: TextStyle(color: achievement.isUnlocked ? Colors.white70 : Colors.white54),
                  ),
                  trailing: achievement.isUnlocked
                      ? const Icon(Icons.check_circle, color: Colors.greenAccent)
                      : const Icon(Icons.lock, color: Colors.white54),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
